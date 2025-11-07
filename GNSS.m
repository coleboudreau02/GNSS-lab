% Lab: GNSS
% Cole Boudreau
% EGN 410
% 3/29/25

clear; clc;

%% Data Orientation & Preparation

proj = projcrs(6347); % NAD83(2011) / UTM zone 18N

% Download the data collected from your cell phone app
cell_pt = gpxread("group3_celllog_GPSlab.gpx"); % in DD
cell_lat = cell_pt.Latitude;
cell_lon = cell_pt.Longitude;
[cell_x, cell_y] = projfwd(proj, cell_lat, cell_lon);

% Download the Garmin gpx file
garmin_pt = gpxread('Group3_garminlog_GPSlab.gpx');
garmin_lat = garmin_pt.Latitude;
garmin_lon = garmin_pt.Longitude;
[garmin_x, garmin_y] = projfwd(proj, garmin_lat, garmin_lon);

% Download the 'fixed' (e.g., RTK-corrected) log data
RTKfix = readtable("ReachCE4_solution_20250326174759.LLH","FileType","text");
RTKfix_lat = RTKfix.Var3;
RTKfix_lon = RTKfix.Var4;
[RTKfix_x, RTKfix_y] = projfwd(proj, RTKfix_lat, RTKfix_lon);

% 'Single' position log data 
RTKsin = readtable("ReachCE4_solution_20250326175405.LLH","FileType","text");
RTKsin_lat = RTKsin.Var3;
RTKsin_lon = RTKsin.Var4;
[RTKsin_x, RTKsin_y] = projfwd(proj, RTKsin_lat, RTKsin_lon);

% Download the 'true' position in the csv file that was averaged from your fixed data
RTKtrue_lat = 34.22850145;
RTKtrue_lon = -77.86935042;
RTKtrue_x = 235692.436;
RTKtrue_y = 3791216.805;


%% Data Synthesis Section

% geographical coordinate system from the different devices
figure(1); clf;
geoscatter(cell_lat,cell_lon,50,'b','filled');
    get(gcf,'position');
    set(gcf,'position',[1,41,2560,1323]);
geobasemap('satellite');
    hold on;
geoscatter(garmin_lat,garmin_lon,50,'r','filled')
geoscatter(RTKfix_lat,RTKfix_lon,50,'y','filled')
geoscatter(RTKsin_lat,RTKsin_lon,50,'c','filled')
geoscatter(RTKtrue_lat,RTKtrue_lon,80,'k+')
    legend('myTracks', 'Garmin 78sc', 'Reach RS2 fixed', 'Reach RS2 single', 'Reach RS2 true', 'FontSize',20)
    gax = gca;
    gax.FontSize = 20;
    title('Geogrpahical Coordinates from the different grades of GNSS receivers','FontSize',22)
saveas(gcf,'GCS_fig1.png');


%% circular error probable(CEP) aka median error radius
CEP_cell = 0.59*(std(cell_x) + std(cell_y));
CEP_garmin = 0.59*(std(garmin_x) + std(garmin_y));
CEP_RTKfix = 0.59*(std(RTKfix_x) + std(RTKfix_y));
CEP_RTKsin = 0.59*(std(RTKsin_x) + std(RTKsin_y));

% Subtract the benchmark ('true') position from all data so that the graph is centered on [0,0].
% cell
cell_x_centered = cell_x - RTKtrue_x;
cell_y_centered = cell_y - RTKtrue_y;
% garmin
garmin_x_centered = garmin_x - RTKtrue_x;
garmin_y_centered = garmin_y - RTKtrue_y;
% RTK fixed
RTKfix_x_centered = RTKfix_x - RTKtrue_x;
RTKfix_y_centered = RTKfix_y - RTKtrue_y;
% RTK single 
RTKsin_x_centered = RTKsin_x - RTKtrue_x;
RTKsin_y_centered = RTKsin_y - RTKtrue_y;

% Plot data from a single receiver and the CEP circle around these data (half of your data will fall inside this circle). 
% The center of your circle should be located at the average position given by the data. 
theta = 0:0.01:2*pi;
% cell CEP plot
cell_x_circ = CEP_cell*cos(theta) + cell_x_centered;
cell_y_circ = CEP_cell*sin(theta) + cell_y_centered;
% garmin CEP plot
garmin_x_circ = mean(CEP_garmin)*cos(theta) + mean(garmin_x_centered);
garmin_y_circ = mean(CEP_garmin)*sin(theta) + mean(garmin_y_centered);
% fixed RTK CEP plot
RTKfix_x_circ = mean(CEP_RTKfix)*cos(theta) + mean(RTKfix_x_centered);
RTKfix_y_circ = mean(CEP_RTKfix)*sin(theta) + mean(RTKfix_y_centered);
% single RTK CEP plot
RTKsin_x_circ = mean(CEP_RTKsin)*cos(theta) + mean(RTKsin_x_centered);
RTKsin_y_circ = mean(CEP_RTKsin)*sin(theta) + mean(RTKsin_y_centered);

figure(2); clf;
    get(gcf,'position');
    set(gcf,'position',[1,41,2560,1323]);
subplot(1,3,1);
    plot(garmin_x_circ,garmin_y_circ,'k')
    hold on;
    plot(garmin_x_centered,garmin_y_centered,'r.')
    axis equal;
    title('(a)');
    legend('CEP','Garmin Centered');
    xlabel('Easting (m, UTM Zone 18N)')
    ylabel('Northing (m, UTM Zone 18N)')
    gax = gca;
    gax.FontSize = 15;
subplot(1,3,2);
    plot(RTKsin_x_circ,RTKsin_y_circ,'k')
    hold on;
    plot(RTKsin_x_centered,RTKsin_y_centered,'c.')
    axis equal;
    title('(b)');
    legend('CEP','Reach RS2 single');
    xlabel('Easting (m, UTM Zone 18N)')
    ylabel('Northing (m, UTM Zone 18N)')
    gax = gca;
    gax.FontSize = 15;
subplot(1,3,3);
    plot(RTKfix_x_circ,RTKfix_y_circ,'k')
    hold on;
    plot(RTKfix_x_centered,RTKfix_y_centered,'b.')
    axis equal;
    title('(c)');
    legend('CEP','Reach RS2 fixed')
    xlabel('Easting (m, UTM Zone 18N)')
    ylabel('Northing (m, UTM Zone 18N)')
    gax = gca;
    gax.FontSize = 15;
saveas(gcf,'CEP_fig2.png');

%% Data Interpretation
% find average error distance (d)
% dist. b/t the true position and the average position from each receiver
% d = sqrt( (x2 - x1)^2 + (y2 - y1)^2 )

% find the mean from each receiver (note cell & RTK true are scalers)
garmin_x_bar = mean(garmin_x);
garmin_y_bar = mean(garmin_y);

RTKfix_x_bar = mean(RTKfix_x);
RTKfix_y_bar = mean(RTKfix_y);

RTKsin_x_bar = mean(RTKsin_x);
RTKsin_y_bar = mean(RTKsin_y);

% avg dist error (cell)
d_cell = sqrt((RTKtrue_x - cell_x)^2 +(RTKtrue_y - cell_y)^2)

% avg dist error (garmin)
d_garmin = sqrt((RTKtrue_x - garmin_x_bar)^2 +(RTKtrue_y - garmin_y_bar)^2)

% avg dist error (RTK single) aka no NTRIP
d_RTKsin = sqrt((RTKtrue_x - RTKsin_x_bar)^2 +(RTKtrue_y - RTKsin_y_bar)^2)

% avg dist error (RTK fixed) with corrections
d_RTKfix = sqrt((RTKtrue_x - RTKfix_x_bar)^2 +(RTKtrue_y - RTKfix_y_bar)^2)

% the receivers; cell, garmin, RTKsingle and RTKfixed has a error 
% dist of 7.77m, 2.47m, 3.08m and 0.77cm, respectively.

% notes: garmin device is NOT precise, whereas RTK single is precise!

