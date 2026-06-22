clc;
clear all;
close all;

%% global variables
global isRecording close_window_pressed statusBar videoFile fluence_unit duration_unit repeat_rate_unit delta_x_unit energy_unit close_while_recording_dlg close_dlg_title close_dlg x_limit y_limit buttons_list buttons_tag_list device_is_connected main_fig defaultPath save_data_started data_matrix default_color close_while_saving_data_dlg about_us_dlg ax marker_line_width dataX_is_saved;

%% units
fluence_unit = 'mj.cm^-2';
duration_unit = 'min';
repeat_rate_unit = 'Hz';
delta_x_unit = 'mm';
energy_unit = 'mj';

%% initial values
initial_values_file = fopen('initial_values.txt');
if initial_values_file == -1
    disp('No initial_values.txt File Found ...');
    fiber_type_values = 'Nufern 20-400 GDF';
    fluence_value = '388';
    duration_value = '10';
    repeat_rate_value = '100';
    delta_x_value = '9';
    energy_value = '27';
    minimum_wavelength = 1075;%[nm]
    maximum_wavelength = 1085;%[nm]
    resolution = 0.05;%[nm]
    minimum_power = -80;%[dBm]
    maximum_power = 0;%[dBm]
    defaultPath = 'd:\results\';
else
    fiber_type_values = split(fgetl(initial_values_file), ':');
    fluence_value = fgetl(initial_values_file);
    duration_value = fgetl(initial_values_file);
    repeat_rate_value = fgetl(initial_values_file);
    delta_x_value = fgetl(initial_values_file);
    energy_value = fgetl(initial_values_file);
    minimum_wavelength = str2num(fgetl(initial_values_file));%[nm]
    maximum_wavelength = str2num(fgetl(initial_values_file));%[nm]
    resolution = str2num(fgetl(initial_values_file));%[nm]
    minimum_power = str2num(fgetl(initial_values_file));%[dBm]
    maximum_power = str2num(fgetl(initial_values_file));%[dBm]
    defaultPath = fgetl(initial_values_file);
    fclose(initial_values_file);
end
    

reflectionBtn_value = 1;
x_limit = [minimum_wavelength maximum_wavelength];%[nm]
y_limit = [minimum_power maximum_power];%[dBm]
unit_conversion = 1e-9;
reflection_radio_value = 1;
data_matrix = [];
col_num = 1;
dataX_is_saved = false;
measurement_condition_is_set = false;
%% window parameters
window_title = 'AQ6370D Optical Spectrum Analyzer';
window_state = 'maximized';
close_dlg = 'Are you sure you want to close the application?';
close_dlg_title = 'Close Confirmation';
close_while_recording_dlg = 'You are recording. Do you want to save video before closing?';
close_while_saving_data_dlg = 'You are collecting data to save. Do you want to save before closing?';
about_us_dlg = "This application has been created by Dr. Shoaib Mirzaei, for working with optical spectrum analyzer AQ6730D. It's been created for fiber componenets subgroup of fiber optic laser at Iranian National Laser Center.";
%window_bg_color = [0 0 0 0]

top_panel_title = 'Information Box';
top_panel_width = 0.96;
top_panel_height = 0.1;
top_panel_position = [0.02, 0.88, top_panel_width, top_panel_height];
top_panel_title_position = 'centertop';
top_panel_title_font_weight = 'bold';
top_panel_labels_startX = 200;
top_panel_labels_startY = 25;
top_panel_label_width = 40;
top_panel_value_width = 80;
top_panel_font_size = 10;
top_panel_font_weight = 'bold';
top_panel_spacing = 25;
top_panel_padding = 10;
top_panel_label_color = 'b';
top_panel_value_color = 'm';
top_panel_date_color = 'b';
top_panel_time_color = 'b';
top_panel_label_list = {[char(955),'0 = '], [char(916), char(923),' = '], [char(955),'1 = '], [char(955),'2 = '], 'P1 = ', 'P2 = ', [char(916), char(955), ' = '], [char(916), 'P = ']};
top_panel_tag_list = {'central_wavelength', 'total_wavelength_interval', 'lower_wavelength_value', 'upper_wavelength_value', 'lower_power_value', 'upper_power_value', 'specified_wavelength_interval', 'specified_power_interval', 'date', 'time'};

left_panel_title = 'Parameters';
left_panel_width = 0.3;
left_panel_height = 0.8;
left_panel_position = [0.02, top_panel_height-0.02, left_panel_width, left_panel_height]; %[x, y, width, height]
left_panel_title_position = 'lefttop';
left_panel_title_font_weight = 'bold';
left_panel_labels_startX = 10;
left_panel_labels_startY = 450;
left_panel_edits_startX = 150;
left_panel_spacing = 30;
left_panel_padding = 10;
left_panel_label_list = {'Fiber Type:', ['Fluence [',fluence_unit,']:'], ['Repeat Rate [', repeat_rate_unit,']:'], [char(916),'x [', delta_x_unit,']:'], ['Energy [', energy_unit,']:'], ['Duration [',duration_unit,']:'], 'Set X Limit [nm]:', 'Set Y Limit [dBm]:', 'Spectrum Type:', 'Lower Wavelength:', 'Upper Wavelength:', 'Lower power:', 'Upper power:'};
left_panel_type_list = {'popupmenu', 'edit', 'edit', 'edit', 'edit', 'edit', 'edit', 'edit', 'radiobutton', 'slider', 'slider', 'slider', 'slider'};
left_panel_tag_list = {'fiber_type', 'fluence', 'reprate', 'delta_x', 'energy', 'duration', 'xlim', 'ylim', 'spectrum_type', {'lower_wavelength_checkbox', 'lower_wavelength_slider'}, {'upper_wavelength_checkbox', 'upper_wavelength_slider'}, {'lower_power_checkbox', 'lower_power_slider'}, {'upper_power_checkbox', 'upper_power_slider'}};
initial_values = {fiber_type_values, fluence_value, repeat_rate_value, delta_x_value, energy_value, duration_value, num2str(x_limit), num2str(y_limit)};

right_panel_title = 'Instantaneous Spectrum';
right_panel_position = [0.33, 0.08, 0.65, 0.8];
right_panel_title_position = 'centertop';
right_panel_title_font_weight = 'bold';

buttons_list = {'Connect to Device', 'Disconnect', 'Start Recording', 'Stop Recording', 'Other Setting', '', 'Start Saving Data', 'Stop Saving Data', 'Save as PNG', '', 'About Us', ''};
buttons_tag_list = {'connecting', 'capture_video', 'other_setting', 'save_data', 'capture_image', 'about_us'};
buttons_callbacks = {@(src, event) connect(src), @(src, event) video_record(src), @(src, event) other_settings(src), @(src, event) save_data(src), @(src, event) save_image(src), @(src, event) about_us(src)};

labels_width = 150;
labels_height = 20;
labels_font_size = 10;
edits_width = 150;
edits_height = 25;
edits_font_size = 10;
buttons_width = 100;
buttons_height = 25;
checkbox_label_width = 150;
checkbox_label_height = 25;
slider_width = 150;
slider_height = 25;
tick_buttons_width = 25;
tick_buttons_height = 25;
radios_width = 70;
radio_font_size = 8;
tick_font_size = 12;
marker_line_width = 1;
statusBar_startX = 30;
status_bar_width = 800;
status_bar_height = 80;
status_bar_color = [127/255 0 1];
status_bar_font_weight = 'bold';
save_data_started = false;
default_color = [0.94 0.94 0.94];

%% create main window and its layouts
main_fig = figure('Name', window_title, 'NumberTitle', 'off', 'WindowState', window_state, 'CloseRequestFcn', @onWindowClose); % 'Color', window_bg_color
topPanel = uipanel('Parent', main_fig, 'Title', top_panel_title, 'FontSize', 12, 'FontWeight', top_panel_title_font_weight, 'TitlePosition', top_panel_title_position, 'Position', top_panel_position);
leftPanel = uipanel('Parent', main_fig, 'Title', left_panel_title, 'FontSize', 12, 'FontWeight', left_panel_title_font_weight, 'TitlePosition', left_panel_title_position, 'Position', left_panel_position);
rightPanel = uipanel('Parent', main_fig, 'Title', right_panel_title, 'FontSize', 12, 'FontWeight', right_panel_title_font_weight, 'TitlePosition', right_panel_title_position, 'Position', right_panel_position);

%% defining top panel controls
for i=1:2:size(top_panel_label_list,2)
    uicontrol('Parent', topPanel, 'Style', 'text', 'String', top_panel_label_list{i}, 'FontSize', top_panel_font_size, 'FontWeight', top_panel_font_weight, 'ForegroundColor', top_panel_label_color, 'HorizontalAlignment', 'left', 'Position', [top_panel_labels_startX + (i-1)*(top_panel_padding+top_panel_label_width + top_panel_value_width), top_panel_labels_startY, top_panel_label_width, labels_height]);
    uicontrol('Parent', topPanel, 'Style', 'text', 'Tag', top_panel_tag_list{i}, 'FontSize', top_panel_font_size, 'FontWeight', top_panel_font_weight, 'ForegroundColor', top_panel_value_color, 'HorizontalAlignment', 'left', 'Position', [top_panel_labels_startX + i*top_panel_label_width + (i-1)*(top_panel_padding+top_panel_value_width), top_panel_labels_startY, top_panel_value_width, labels_height]);
    uicontrol('Parent', topPanel, 'Style', 'text', 'String', top_panel_label_list{i+1}, 'FontSize', top_panel_font_size, 'FontWeight', top_panel_font_weight, 'ForegroundColor', top_panel_label_color, 'HorizontalAlignment', 'left', 'Position', [top_panel_labels_startX + (i-1)*(top_panel_padding+top_panel_label_width + top_panel_value_width), top_panel_labels_startY-top_panel_spacing, top_panel_label_width, labels_height]);
    uicontrol('Parent', topPanel, 'Style', 'text', 'Tag', top_panel_tag_list{i+1}, 'FontSize', top_panel_font_size, 'FontWeight', top_panel_font_weight, 'ForegroundColor', top_panel_value_color, 'HorizontalAlignment', 'left', 'Position', [top_panel_labels_startX + i*top_panel_label_width + (i-1)*(top_panel_padding+top_panel_value_width), top_panel_labels_startY-top_panel_spacing, top_panel_value_width, labels_height]);
end
i = size(top_panel_label_list,2)+1;
date = uicontrol('Parent', topPanel, 'Style', 'text', 'Tag', top_panel_tag_list{i}, 'FontSize', top_panel_font_size, 'FontWeight', top_panel_font_weight, 'ForegroundColor', top_panel_date_color, 'HorizontalAlignment', 'center', 'Position', [top_panel_labels_startX + (i-1)*top_panel_label_width + (i-2)*(top_panel_padding+top_panel_value_width), top_panel_labels_startY, top_panel_value_width, labels_height]);
time = uicontrol('Parent', topPanel, 'Style', 'text', 'Tag', top_panel_tag_list{i+1}, 'FontSize', top_panel_font_size, 'FontWeight', top_panel_font_weight, 'ForegroundColor', top_panel_time_color, 'HorizontalAlignment', 'center', 'Position', [top_panel_labels_startX + (i-1)*top_panel_label_width + (i-2)*(top_panel_padding+top_panel_value_width), top_panel_labels_startY-top_panel_spacing, top_panel_value_width, labels_height]);

%% defining left panel controls
for i=1:1:size(left_panel_label_list,2)
    % this line create labels
    uicontrol('Parent', leftPanel, 'Style', 'text', 'String', left_panel_label_list{i}, 'FontSize', labels_font_size, 'HorizontalAlignment', 'left', 'Position', [left_panel_labels_startX, left_panel_labels_startY - (i-1)*(left_panel_spacing+left_panel_height), labels_width, labels_height]);
    if strcmp(left_panel_label_list{i},'Spectrum Type:')
        uicontrol('Parent', leftPanel, 'Style', 'radiobutton', 'Tag', 'reflection_radio_button', 'String', 'Reflection', 'FontSize', radio_font_size, 'Position', [left_panel_edits_startX, left_panel_labels_startY - (i-1)*(left_panel_spacing+left_panel_height), radios_width, buttons_height], 'Callback', @(src, event) radioCallback(src));
        uicontrol('Parent', leftPanel, 'Style', 'radiobutton', 'Tag', 'transmission_radio_button', 'String', 'Transmission', 'FontSize', radio_font_size, 'Position', [left_panel_edits_startX+radios_width+left_panel_padding, left_panel_labels_startY - (i-1)*(left_panel_spacing+left_panel_height), buttons_width, buttons_height], 'Callback', @(src, event) radioCallback(src));
    % this lines create buttons for applying X and Y limits
    elseif i > find(contains(left_panel_label_list,'Spectrum'))
        uicontrol('Parent', leftPanel, 'Style', 'checkbox', 'Tag', left_panel_tag_list{i}{1}, 'String', left_panel_label_list{i}, 'Position', [left_panel_labels_startX, left_panel_labels_startY - (i-1)*(left_panel_spacing+left_panel_height), checkbox_label_width, checkbox_label_height]);
        uicontrol('Parent', leftPanel, 'Style', left_panel_type_list{i}, 'Tag', left_panel_tag_list{i}{2}, 'Position', [left_panel_edits_startX, left_panel_labels_startY - (i-1)*(left_panel_spacing+left_panel_height), slider_width, slider_height]);
    else
        uicontrol('Parent', leftPanel, 'Style', left_panel_type_list{i}, 'Tag', left_panel_tag_list{i}, 'String', initial_values{i}, 'FontSize', edits_font_size, 'Position', [left_panel_edits_startX, left_panel_labels_startY - (i-1)*(left_panel_spacing+left_panel_height), edits_width, edits_height]);
    end
    if strcmp(left_panel_label_list{i},'Set X Limit [nm]:')
        uicontrol('Parent', leftPanel, 'Style', 'pushbutton', 'String', char(10004), 'FontSize', tick_font_size, 'Position', [left_panel_edits_startX+edits_width+left_panel_padding, left_panel_labels_startY - (i-1)*(left_panel_spacing+left_panel_height), tick_buttons_width, tick_buttons_height], 'Callback', @(src, event) set_xlim());
    end
    if strcmp(left_panel_label_list(i),'Set Y Limit [dBm]:')
        uicontrol('Parent', leftPanel, 'Style', 'pushbutton', 'String', char(10004), 'FontSize', tick_font_size, 'Position', [left_panel_edits_startX+edits_width+left_panel_padding, left_panel_labels_startY - (i-1)*(left_panel_spacing+left_panel_height), tick_buttons_width, tick_buttons_height], 'Callback', @(src, event) set_ylim());
    end
end
statusBar = uicontrol('Parent', main_fig, 'Style', 'text', 'String', 'Program is Ready.', 'ForegroundColor', status_bar_color, 'FontSize', labels_font_size, 'FontWeight', status_bar_font_weight, 'HorizontalAlignment', 'left', 'Position', [statusBar_startX, left_panel_labels_startY - 16*left_panel_spacing, status_bar_width, status_bar_height]);
% create buttons
for i=1:1:size(buttons_tag_list,2)/2
    uicontrol('Parent', leftPanel, 'Style', 'pushbutton', 'Tag', buttons_tag_list{i}, 'String', buttons_list(2*i-1), 'Position', [left_panel_labels_startX+(i-1)*(buttons_width+left_panel_padding), left_panel_labels_startY - size(left_panel_label_list,2)*(left_panel_spacing+left_panel_height), buttons_width, buttons_height], 'Callback', buttons_callbacks(i));
    uicontrol('Parent', leftPanel, 'Style', 'pushbutton', 'Tag', buttons_tag_list{i+size(buttons_tag_list,2)/2}, 'String', buttons_list(2*i-1+size(buttons_tag_list,2)), 'Position', [left_panel_labels_startX+(i-1)*(buttons_width+left_panel_padding), left_panel_labels_startY - buttons_height - left_panel_padding - size(left_panel_label_list,2)*(left_panel_spacing+left_panel_height), buttons_width, buttons_height], 'Callback', buttons_callbacks(i+size(buttons_tag_list,2)/2));
end

%% ui initial condition
isRecording = false;
close_window_pressed = false;
set(findobj('Tag', 'reflection_radio_button'), 'Value', 1);
%% right panel controls
ax = axes('Parent', rightPanel, 'Position', [0.1, top_panel_height, 0.85, 0.85]);

%% get neccessary objects by tag
lower_wavelength_checkbox = findobj('Tag', 'lower_wavelength_checkbox');
upper_wavelength_checkbox = findobj('Tag', 'upper_wavelength_checkbox');
lower_power_checkbox = findobj('Tag', 'lower_power_checkbox');
upper_power_checkbox = findobj('Tag', 'upper_power_checkbox');
lower_wavelength_slider = findobj('Tag', 'lower_wavelength_slider');
upper_wavelength_slider = findobj('Tag', 'upper_wavelength_slider');
lower_power_slider = findobj('Tag', 'lower_power_slider');
upper_power_slider = findobj('Tag', 'upper_power_slider');
central_wavelength_value = findobj('Tag','central_wavelength');
total_wavelength_interval_value = findobj('Tag','total_wavelength_interval');
lower_wavelength_value = findobj('Tag','lower_wavelength_value');
upper_wavelength_value = findobj('Tag','upper_wavelength_value');
specified_wavelength_interval_value = findobj('Tag','specified_wavelength_interval');
lower_power_value = findobj('Tag','lower_power_value');
upper_power_value = findobj('Tag','upper_power_value');
specified_power_interval = findobj('Tag','specified_power_interval');

%% main loop
%dataX = linspace(0,4*pi,1000);
%o = 1;
grid on;

while ~close_window_pressed
    date_value = datestr(datetime('now'), 'yyyy-mm-dd');
    time_value = datestr(datetime('now'), 'HH-MM-SS');
    date.String = date_value;
    time.String = time_value;
    if device_is_connected
        if ~measurement_condition_is_set
            % set measurement conditions(No error check)
            mexOSASend(':TRAC:ACT TRA');
            mexOSASend([':SENS:WAV:STAR ',num2str(minimum_wavelength),'nm']);
            mexOSASend([':SENS:WAV:STOP ',num2str(maximum_wavelength) ,'nm']);
            mexOSASend([':SENS:BAND ', num2str(resolution), 'nm']);
            mexOSASend(':SENS:SENS NORMAL');
            mexOSASend(':SENS:SWE:SPE 2x');
        end
        
        %% drawing main plot
        ret = mexOSASweepSingle;
        if ret ~= 0
           ret = mexOSAGetLastError;
           statusBar.String = 'Sweep error';
           device_is_connected = false;
           pause(0.1);
        else
           [ret, dataX, dataY] = mexOSAGetTrace('TRA');
           if ret ~= 0
               ret = mexOSAGetLastError;
               statusBar.String = 'trace getting error';
               device_is_connected = false;
               pause(0.1);
           else
                %% data saving process
                if save_data_started
                    if dataX_is_saved
                        data_matrix(:,col_num) = dataY;
                        col_num = col_num + 1;
                    else
                        data_matrix(:,1) = dataX;
                        col_num = col_num + 1;
                        dataX_is_saved = true;
                    end
                else
                    col_num = 1;
                end
                %% plot main data
                plot(ax, dataX/unit_conversion, dataY);
                grid on;
                xlim(x_limit);
                ylim(y_limit);
                xlabel(strcat('Wavelength [nm]'));
                ylabel(strcat('Power [dBm]'));
                draw_markers();
                % update top panel values
                central_wavelength_value.String = [num2str(x_limit(1) + (x_limit(2)-x_limit(1))/2), ' nm'];
                total_wavelength_interval_value.String = [num2str(x_limit(2)-x_limit(1)), ' nm'];
                %% recording video to hard disk
                drawnow;
                if isRecording
                    frame = getframe(main_fig);
                    writeVideo(videoFile, frame);
                end
           end
        end
    else
        connect_button = findobj('Tag', 'connecting');
        connect_button.BackgroundColor = default_color;
        connect_button.String = buttons_list(1);
        device_is_connected = false;
        statusBar.String = 'Device is Disconnected.';
        pause(0.1);
    end
end


%% ----------------------------defining required functions---------------------------------
function draw_markers()
    global x_limit y_limit ax marker_line_width;
    lower_wavelength_checkbox = findobj('Tag', 'lower_wavelength_checkbox');
    upper_wavelength_checkbox = findobj('Tag', 'upper_wavelength_checkbox');
    lower_power_checkbox = findobj('Tag', 'lower_power_checkbox');
    upper_power_checkbox = findobj('Tag', 'upper_power_checkbox');
    lower_wavelength_slider = findobj('Tag', 'lower_wavelength_slider');
    upper_wavelength_slider = findobj('Tag', 'upper_wavelength_slider');
    lower_power_slider = findobj('Tag', 'lower_power_slider');
    upper_power_slider = findobj('Tag', 'upper_power_slider');
    central_wavelength_value = findobj('Tag','central_wavelength');
    total_wavelength_interval_value = findobj('Tag','total_wavelength_interval');
    lower_wavelength_value = findobj('Tag','lower_wavelength_value');
    upper_wavelength_value = findobj('Tag','upper_wavelength_value');
    specified_wavelength_interval_value = findobj('Tag','specified_wavelength_interval');
    lower_power_value = findobj('Tag','lower_power_value');
    upper_power_value = findobj('Tag','upper_power_value');
    specified_power_interval = findobj('Tag','specified_power_interval');

    %% drawing markers on the figure
    if lower_wavelength_checkbox.Value == 1
        lower_wavelength_slider.Enable = 'on';
        hold on;
        value = (x_limit(1) + lower_wavelength_slider.Value * (x_limit(2) - x_limit(1)));%*unit_conversion;
        plot(ax, [value, value], [y_limit(1), y_limit(2)], 'r--', 'DisplayName', 'Vertical Line', 'LineWidth', marker_line_width);
        hold off;
        lower_wavelength_value.String = [num2str(value), ' nm'];%/unit_conversion
    else
        lower_wavelength_slider.Enable = 'off';
    end
    %---------------------------------------------------
    if upper_wavelength_checkbox.Value == 1
        upper_wavelength_slider.Enable = 'on';
        hold on;
        value = (x_limit(1) + upper_wavelength_slider.Value * (x_limit(2) - x_limit(1)));%*unit_conversion;
        plot(ax, [value, value], [y_limit(1), y_limit(2)], 'r--', 'DisplayName', 'Vertical Line', 'LineWidth', marker_line_width);
        hold off;
        upper_wavelength_value.String = [num2str(value), ' nm'];%/unit_conversion
    else
        upper_wavelength_slider.Enable = 'off';
    end
    %---------------------------------------------------
    if lower_wavelength_checkbox.Value == 1 && upper_wavelength_checkbox.Value == 1
        value = abs(  (upper_wavelength_slider.Value - lower_wavelength_slider.Value) * (x_limit(2) - x_limit(1))  );  
        specified_wavelength_interval_value.String = [num2str(value), ' nm'];
    end
    %---------------------------------------------------
    if lower_power_checkbox.Value == 1
        lower_power_slider.Enable = 'on';
        hold on;
        value = y_limit(1) + lower_power_slider.Value * (y_limit(2) - y_limit(1));
        plot(ax, [x_limit(1), x_limit(2)], [value, value], 'r--', 'DisplayName', 'Vertical Line', 'LineWidth', marker_line_width);%*unit_conversion
        hold off;
        lower_power_value.String = [num2str(value), ' dBm'];
    else
        lower_power_slider.Enable = 'off';
    end
    %---------------------------------------------------
    if upper_power_checkbox.Value == 1
        upper_power_slider.Enable = 'on';
        hold on;
        value = y_limit(1) + upper_power_slider.Value * (y_limit(2) - y_limit(1));
        plot(ax, [x_limit(1), x_limit(2)], [value, value], 'r--', 'DisplayName', 'Vertical Line', 'LineWidth', marker_line_width);% *unit_conversion
        hold off;
        upper_power_value.String = [num2str(value), ' dBm'];
    else
        upper_power_slider.Enable = 'off';
    end
    if lower_power_checkbox.Value == 1 && upper_power_checkbox.Value == 1
        value = abs(  (upper_power_slider.Value - lower_power_slider.Value) * (y_limit(2) - y_limit(1))  );  
        specified_power_interval.String = [num2str(value), ' dBm'];
    end

end


function fname = make_filename(extension)
    global defaultPath fluence_unit duration_unit repeat_rate_unit delta_x_unit energy_unit;
    fiber_type = findobj('Tag', 'fiber_type');
    fiber_types = get(fiber_type, 'String');
    fiber_type_value = fiber_types{get(fiber_type, 'Value')};
    fluence_value = get(findobj('Tag', 'fluence'), 'String');
    repeat_rate_value = get(findobj('Tag', 'reprate'), 'String');
    delta_x_value = get(findobj('Tag', 'delta_x'), 'String');
    energy_value = get(findobj('Tag', 'energy'), 'String');
    duration_value = get(findobj('Tag', 'duration'), 'String');
    reflectionBtn = findobj('Tag', 'reflection_radio_button');
    if reflectionBtn.Value == 1
        spectrum_type = 'reflection';
    else
        spectrum_type = 'transmission';
    end
    % --------------- create file name and required folder ----
    currentDateTime = datestr(datetime('now'), 'yyyy-mm-dd_HH-MM-SS');
    folderPath = [defaultPath, fiber_type_value];
    if ~exist(folderPath, 'dir')
        mkdir(folderPath); 
    end
    fname = fullfile(folderPath, [currentDateTime, ' ',duration_value, duration_unit, ' ',fluence_value, fluence_unit, ' ',repeat_rate_value, repeat_rate_unit, ' ',delta_x_value, delta_x_unit, ' ',energy_value, energy_unit, ' ', spectrum_type, '.', extension]);
end

function save_image(src)
    global main_fig statusBar;
    image_path = make_filename('png');
    saveas(main_fig, image_path);
    statusBar.String = ['image has been saved at   ==>   ',image_path];
end
%% a function that controls connection to the device
function connect(src)
    global device_is_connected buttons_list statusBar default_color;
    if device_is_connected
        ret = mexOSAComEnd;
        if ret == 0 % successfully disconnected
            src.BackgroundColor = default_color;
            src.String = buttons_list(1);
            device_is_connected = false;
            statusBar.String = 'Device Disconnected Successfully.';
        else % print the error occuring while disconnecting device
            ret = mexOSAGetLastError;
        end
    else
        ret = mexOSAComStart(4, '192.168.1.35,10001,anonymous,');
        if ret == 0% Error Check
            src.BackgroundColor = 'c';
            src.String = buttons_list(2);
            device_is_connected = true;
            statusBar.String = 'Device Connected Successfully.';
        else
            ret = mexOSAGetLastError;
            statusBar.String = ret;
            return;
        end
        %ret = mexOSASetTimeout(300);% set timeout(30sec)
        ret = 0;
        if ret ~= 0
            ret = mexOSAGetLastError;
            statusBar.String = ret;
        end
    end
end

%% for when you push record button
function video_record(src)
    global buttons_list default_color;
    video_path = make_filename('mp4');
    if strcmp(src.String, buttons_list(3))
       src.String = buttons_list(4);
       src.BackgroundColor = 'g';
       startRecording(video_path);
    else
        startRecording(video_path);
        src.String = buttons_list(3);
        src.BackgroundColor = default_color;
    end
end

%% start recording
function startRecording(video_path)
    global isRecording videoFile statusBar;
    if ~isRecording
        isRecording = true;
        videoFile = VideoWriter(video_path, 'MPEG-4');
        videoFile.FrameRate = 0.5;
        videoFile.Quality = 100;
        open(videoFile);
        statusBar.String = 'Recording started ...';
    else
        isRecording = false;
        close(videoFile);
        statusBar.String = ['Recording stopped and saved in  ==>  ', video_path];
    end
end
%% check if reflection or transmission spectrum is on the graph
function radioCallback(src)
    reflectionBtn = findobj('Tag', 'reflection_radio_button');
    transmissionBtn = findobj('Tag', 'transmission_radio_button');
    if strcmp( src.String, 'Reflection')
        transmissionBtn.Value = 0;
        reflectionBtn.Value = 1;
    else
        transmissionBtn.Value = 1;
        reflectionBtn.Value = 0;
    end
end
%% set x and y limits on plot
function set_xlim()
    global x_limit statusBar;
    result = split(get(findobj('Tag', 'xlim') ,'String'));
    if size(result) == [2 1]
        x_limit = str2double(result);
    else
        statusBar.String = 'Invalid Inputs for X limits!';
    end
end

function set_ylim()
    global y_limit statusBar;
    result = split(get(findobj('Tag', 'ylim') ,'String'));
    if size(result) == [2 1]
        y_limit = str2double(result);
    else
        statusBar.String = 'Invalid Inputs for Y limits!';
    end
end

function other_settings(src)
    about_dlg =  dialog('Position',[300 300 300 150],'Name','Other Settings');
    uicontrol('Parent',about_dlg, 'Style', 'text', 'FontWeight', 'bold', 'HorizontalAlignment', 'left', 'ForegroundColor', [1 0 0.5], 'Position',[10 70 290 70], 'String', 'Other Setting Needs attention');
    uicontrol('Parent',about_dlg, 'Position',[85 20 70 25], 'String','Ok', 'Callback','delete(gcf)');
end

function save_data(src)
    global default_color save_data_started data_matrix statusBar buttons_list buttons_tag_list dataX_is_saved;
    if save_data_started
        src.BackgroundColor = default_color;
        index = find(contains(buttons_tag_list, 'save_data'));
        src.String = buttons_list{2*index-1};
        save_data_started = false;
        file_path = make_filename('csv');
        csvwrite(file_path ,data_matrix);
        dataX_is_saved = false;
        statusBar.String = ['Data has been column-wisely saved  to   =>   ', file_path];
    else
        index = find(contains(buttons_tag_list, 'save_data'));
        src.BackgroundColor = 'g';
        src.String = buttons_list{2*index};
        save_data_started = true;
        statusBar.String = 'Saving Data started ...';
    end
end

function about_us(src)
    global about_us_dlg;
    about_dlg =  dialog('Position',[300 300 300 150],'Name','About Us');
    uicontrol('Parent',about_dlg, 'Style', 'text', 'FontWeight', 'bold', 'HorizontalAlignment', 'left', 'ForegroundColor', [1 0 0.5], 'Position',[10 70 290 70], 'String', about_us_dlg);
    uicontrol('Parent',about_dlg, 'Position',[85 20 70 25], 'String','Ok', 'Callback','delete(gcf)');
end

function save_initial_values()
    file_id = fopen('initial_values.txt', 'w');
    write(file_id, 'x');
    fclose(file_id);
    disp('Needs attention')
end

%% when close window ask for approval depending on the recording situation
function onWindowClose(src, ~)
    global close_window_pressed isRecording close_while_recording_dlg close_dlg_title close_dlg device_is_connected save_data_started close_while_saving_data_dlg;
    if isRecording
        choice = questdlg(close_while_recording_dlg, close_dlg_title, 'Yes', 'No', 'No');
        switch choice
            case 'Yes'
                stopRecording();
            case 'No'
                return;
        end
    end
    if save_data_started
        choice = questdlg(close_while_saving_data_dlg, close_dlg_title, 'Yes', 'No', 'No');
        switch choice
            case 'Yes'
                save_data();
            case 'No'
                return;
        end
    end
    
    choice = questdlg(close_dlg, close_dlg_title, 'Yes', 'No', 'No');
    switch choice
        case 'Yes'
            if device_is_connected
                connect(findobj('Tag', 'connecting'));
            end
            delete(src);
            %save_initial_values();
            close_window_pressed = true;
        case 'No'
            return;     
    end
end