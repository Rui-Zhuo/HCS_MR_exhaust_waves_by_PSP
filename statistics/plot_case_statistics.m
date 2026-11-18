% PLOT_CASE_STATISTICS Display the sign of inside-minus-outside statistics.
% Input: a frequency header row followed by one row per event.
% Run a statistics script with slt_freq=0 and output saving enabled first.

clear; close all;
project_root = fileparts(fileparts(mfilename('fullpath')));
addpath(project_root);
cfg = hcs.default_config();
stamp = 'plotted by plot\_case\_statistics.m';
save_or_not = cfg.save_outputs;
slt_or_not = 1;
%% import data
work_dir = cfg.statistics_root;
qual_dir = 'theta_k_B0_mean';
data_file = fullfile(work_dir, [qual_dir, '_delta_sign.csv']);
data_mat = importdata(data_file);
%% extract data
data_size = size(data_mat);

case_arr = 1:(data_size(1)-1);
% Use all available event rows; older tables may contain extra events.
case_slt_ind = 1:numel(case_arr);
case_slt = case_arr(case_slt_ind);

freq_arr = data_mat(1,:).';
% Retain the historical displayed frequency bins when present.
freq_slt_ind = 21:min(37, numel(freq_arr));
assert(~isempty(freq_slt_ind), 'The table must contain at least 21 frequency bins.');
freq_slt = freq_arr(freq_slt_ind).';

qual_mat = data_mat(2:end,freq_slt_ind).';
qual_slt = qual_mat(:,case_slt_ind);
%% select plot
if slt_or_not == 0
    case_plot = 1 : length(case_arr);
    qual_plot = qual_mat;
elseif slt_or_not == 1
    case_plot = 1 : length(case_slt);
    qual_plot = qual_slt;
end
%% plot figure
figure();
FontSize = 20;
LineWidth = 2;

pc = pcolor(case_plot,freq_slt,qual_plot);
cb = colorbar;
set(cb,'Ticks',[-1,0,1]);
colormap gray;
xlim([1 length(case_plot)+1]);
xlabel('case index');
ylabel('freq [Hz]');
axis square
set(gca,'TickDir','out','XTick',[1:length(case_plot)],'YScale','log','LineWidth',LineWidth,'FontSize',FontSize);
