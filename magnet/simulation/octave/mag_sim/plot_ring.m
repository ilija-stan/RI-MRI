function plot_ring(magnets,Ri,Ro)

figure;
hold on;
axis equal;
grid on;

title('Project Proton - Halbach Ring');

xlabel('X [m]');
ylabel('Y [m]');

th = linspace(0,2*pi,400);

plot(Ri*cos(th),Ri*sin(th),'k');
plot(Ro*cos(th),Ro*sin(th),'k');

for k=1:length(magnets)

    x = magnets(k).r(1);
    y = magnets(k).r(2);

    plot(x,y,'bo');

    text(x,y,num2str(k));

    quiver(x,y,...
           magnets(k).m(1)*0.01,...
           magnets(k).m(2)*0.01,...
           0,'r');

end

end
