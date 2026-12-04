import serial
import subprocess
import threading
import queue
import time
import csv
import re
import statistics
from datetime import datetime

# ------------------------------------------------------------
# CONFIGURATION
# ------------------------------------------------------------

GRBL_PORT = "/dev/ttyUSB0"
ARDUINO_PORT = "/dev/ttyACM0"
BAUD_ARDUINO = 115200
BAUD_GRBL = 115200
SETTLE_TIME = 2.0


#POSITIONS = [-32.5, 32.5]
# POSITIONS = [-32.5, -27.5, -16.5, 16.5, 27.5, 32.5]
# POSITIONS = [-32.5, -27.5, -16.5, -5.5, 5.5, 16.5, 27.5, 32.5]
POSITIONS = [-32.5, -27.5, -22.5, -16.5, -5.5, 5.5, 16.5, 22.5, 27.5, 32.5]

#zPOSITIONS = [-32.5, -27.5, -16.5, 16.5, 27.5, 32.5]
#xPOSITIONS = [-50, -40, -32.5, -27.5, -16.5, 16.5, 27.5, 32.5, 40, 50]
#y
POSITIONS = [-25, -20, -15, -10, -5, -0, 5, 10, 15, 20, 25]

REF_X = 0.0
REF_Y = 0.0
REF_Z = 0.0

SAMPLES = 5
READ_TIMEOUT = 30.0


# ------------------------------------------------------------
# GRBL FUNCTIONS
# ------------------------------------------------------------

def grbl_command(cmd):

    grbl.write((cmd + "\n").encode())

    while True:

        line = grbl.readline().decode(
            errors="ignore"
        ).strip()

        if line == "ok":
            return

        if line.startswith("error"):
            raise RuntimeError(
                f"GRBL error for '{cmd}': {line}"
            )


def get_grbl_status():

    grbl.write(b"?")

    return grbl.readline().decode(
        errors="ignore"
    ).strip()


def wait_until_idle():

    while True:

        status = get_grbl_status()

        if status.startswith("<Idle"):
            return status

        if status.startswith("<Alarm"):
            raise RuntimeError(
                f"GRBL alarm: {status}"
            )

        time.sleep(0.05)


def move_to(x, y, z):

    cmd = f"G0 X{x:.3f} Y{y:.3f} Z{z:.3f}"

    grbl_command(cmd)

    return wait_until_idle()


# ------------------------------------------------------------
# UT804 VIA SIGROK
# ------------------------------------------------------------


# ------------------------------------------------------------
# MEASUREMENT
# ------------------------------------------------------------


def read_adc():

    arduino.reset_input_buffer()
    arduino.write(b"READ\n")

    while True:
        line = arduino.readline().decode(errors="ignore").strip()

        if not line:
            raise RuntimeError("Timeout waiting for Arduino")

        if line.startswith("DATA,"):
            fields = line.split(",")

            if len(fields) != 5:
                raise RuntimeError(f"Bad Arduino data: {line}")

            return float(fields[1]), float(fields[2]), float(fields[3]), float(fields[4])
            



def measure(writer, file, kind, number, x, y, z):

    print(
        f"\n{kind:3s} {number:3d}  "
        f"X={x:+7.3f} "
        f"Y={y:+7.3f} "
        f"Z={z:+7.3f}"
    )

    move_to(x, y, z)

    time.sleep(SETTLE_TIME)

    # voltage = read_ut804()
    # BNC , Temp, SS495, Supply Voltage
    v_bnc, a0, a1, a2 = read_adc()
    supply_v = 2.007 * a2
    # v_gm08   = 2.0 *(v_bnc - a2)
    v_gm08   = 2.0 * (v_bnc - a2)
    hall_ratio = a1 / supply_v if supply_v > 0.1 else float("nan")

    print(f"  GM08 = {v_gm08:.4f} V  V_BNC = {v_bnc:.4f} V")

    writer.writerow([
        kind, number, x, y, z,
        f"{v_gm08:.6f}",
        f"{a0:.6f}",
        f"{a1:.6f}",
        f"{a2:.6f}",
        f"{supply_v:.6f}",
        f"{hall_ratio:.8f}",
        datetime.now().isoformat(timespec="seconds")
    ])

    file.flush()


# ------------------------------------------------------------
# MAIN
# ------------------------------------------------------------

grbl = None
arduino = None

try:


    # ----------------------------------------
    # INITIALIZE GRBL
    # ----------------------------------------

    print("Opening GRBL...")

    grbl = serial.Serial(
        GRBL_PORT,
        BAUD_GRBL,
        timeout=2
    )
    arduino = serial.Serial(ARDUINO_PORT, BAUD_ARDUINO, timeout=2)
    time.sleep(2)
    arduino.reset_input_buffer()
    time.sleep(2)

    grbl.reset_input_buffer()

    grbl.write(b"\r\n\r\n")

    time.sleep(2)

    grbl.reset_input_buffer()

    grbl_command("G21")
    grbl_command("G90")

    input(
        "Check CNC zero and travel path. "
        "Press ENTER to start..."
    )

    # ----------------------------------------
    # CSV
    # ----------------------------------------

    filename = datetime.now().strftime(
        "RI_Proton_B0_UT804_%Y%m%d_%H%M%S.csv"
    )

    total = len(POSITIONS) ** 3
    print(f"Output file: {filename}")
    print(f"Measurement points: {total}")

    with open(filename, "w", newline="") as file:

        writer = csv.writer(file)

        writer.writerow([
    "type", "point", "x_mm", "y_mm", "z_mm",
    "GM08_V", "A0_V", "A1_V", "A2_V",
    "supply_V", "Hall_ratio", "timestamp"
])

        # Initial center reference
        measure(
            writer, file, "REF", 0,
            REF_X, REF_Y, REF_Z
        )

        point = 0

        for z in POSITIONS:

            for y in POSITIONS:

                for x in POSITIONS:

                    point += 1

                    print(
                        f"{point}/{total}",
                        end="  "
                    )

                    measure(
                        writer,
                        file,
                        "MAP",
                        point,
                        x, y, z
                    )

            # Center reference after each Z layer
            measure(
                writer,
                file,
                "REF",
                point,
                REF_X, REF_Y, REF_Z
            )

        # Final center reference
        measure(
            writer,
            file,
            "REF",
            point,
            REF_X, REF_Y, REF_Z
        )

    print()
    print("B0 mapping finished.")
    print(f"{total} points stored in {filename}")

except KeyboardInterrupt:

    print("\nStopped by user.")

except Exception as e:

    print(f"\nERROR: {e}")



if arduino is not None:
    arduino.close()
    
    if grbl is not None:
        grbl.close()
