#include <Wire.h>
#include <Adafruit_ADS1X15.h>

Adafruit_ADS1115 ads;
// Number of readings averaged for each measurement point
const int N_AVG = 16;

void setup()
{
    Serial.begin(115200);
    Wire.begin();

    if (!ads.begin()) {
        Serial.println("ERROR,ADS1115_NOT_FOUND");
        while (1);
    }

    // ±4.096 V ADC full scale
    ads.setGain(GAIN_ONE);

     // ±1.024 V ADC full scale
    // ads.setGain(GAIN_FOUR);

    // 24.10.2026
    //ads.setGain(GAIN_SIXTEEN);  // ±0.256 V range

    // ADS1115 data rate
    // ads.setDataRate(RATE_ADS1115_128SPS);
    
    // 24.10.2026 
    ads.setDataRate(RATE_ADS1115_64SPS);

    Serial.println("READY");
}


float readAverageVoltage(uint8_t channel)
{
    long sum = 0;

    for (int i = 0; i < N_AVG; i++) {
        int16_t raw = ads.readADC_SingleEnded(channel);
        sum += raw;
    }

    float average = (float)sum / N_AVG;

    // GAIN_ONE:
    // ±4.096 V / 32768 = 0.000125 V/count
    return (average * 0.000125); //  - 0.001125; // 0.0000625; //0.000125;

    // GAIN_FOUR
    // 1.024 V  / 32768
    //return average * 0.00003125;

    // 24.10.2026
    // return average * ads.computeVolts(1);
}


void takeMeasurement()
{
    float vA0 = readAverageVoltage(0);      // 0 GND
    float vA1 = readAverageVoltage(1);      // 1 Temperature BNC
    float vA2 = readAverageVoltage(2);      // 2 POWER SUPPLY 2.5V
    float vA3 = readAverageVoltage(3);      // 3 GM08 BNC
    
    Serial.print("DATA,");
    Serial.print(vA3,6);          // GM08
    Serial.print(",");
    Serial.print(vA0,6);          // GND
    Serial.print(",");
    Serial.print(vA1,6);          // Temperature
    Serial.print(",");
    Serial.println(vA2,6);         // POWER SUPPLY

}


void loop()
{


    if (Serial.available()) {

        String cmd = Serial.readStringUntil('\n');
        cmd.trim();

        if (cmd == "READ") {
            takeMeasurement();
        }
        else if (cmd == "PING") {
            Serial.println("OK");
        }
        else {
            Serial.println("ERROR,UNKNOWN_COMMAND");
        }
    }


//      takeMeasurement();
//      delay(1000);
}
