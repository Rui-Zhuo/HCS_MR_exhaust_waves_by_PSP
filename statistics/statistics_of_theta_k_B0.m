% STATISTICS_OF_THETA_K_B0 Compare folded wavevector angles inside/outside.
% Input matrices are frequency x time; angles are in degrees (0 to 90).
% slt_freq=0 processes each event; slt_freq=1 compares all events near 0.1 Hz.

clear; close all;
project_root = fileparts(fileparts(mfilename('fullpath')));
addpath(project_root);
cfg = hcs.default_config();
events = hcs.case_catalog();
events = events(hcs.statistics_case_order());
stamp = 'plotted by statistics\_of\_theta\_k\_B0.m';
save_or_not = cfg.save_outputs;
slt_freq = 1;
%% select case
work_dir = cfg.analysis_root;
case_num = numel(events);
case_dir_lst = char({events.id});
%% select frequency
freq_num = 67;
freq_lst = zeros(case_num,freq_num);
mean_inside_lst = zeros(case_num,freq_num); % mean value of inside theta_{kB0} distribution
mean_outside_lst = zeros(case_num,freq_num); % mean value of outside theta_{kB0} distribution
cm_inside_lst = zeros(case_num,freq_num);
cm_outside_lst = zeros(case_num,freq_num);
%% analyses
if slt_freq == 0
    %% plot histogram of six frequencies
    for i_case = 1 : case_num
        case_dir = case_dir_lst(i_case,:);
        data_dir = fullfile(work_dir, case_dir);
        %% import data
        freq_arr = importdata(fullfile(data_dir, 'freq.csv'));
        theta_inside = importdata(fullfile(data_dir, 'theta_k_B0_inside.csv'));
        theta_outside = importdata(fullfile(data_dir, 'theta_k_B0_outside.csv'));
        freq_slt = [0.01,0.05,0.10,0.15,0.20,0.25];
        mark_lst = ['a','b','c','d','f','g'];
        %% plot cc(|B|,Np); [require freq < 0.5 Hz]
        figure();
        FontSize = 12;
        displacement = 0;

        for i_freq = 1 : 6
            subplot(2,3,i_freq)
            [index_sub, freq_sub] = hcs.nearest_frequency_index( ...
                freq_arr, freq_slt(i_freq));
            h61 = histogram(theta_outside(index_sub,:),'BinLimits',[0,90],'NumBins',20,'Normalization','pdf','LineWidth',2,'FaceColor','none','EdgeColor','k');
            hold on
            h62 = histogram(theta_inside(index_sub,:),'BinLimits',[0,90],'NumBins',20,'Normalization','pdf','LineWidth',2,'FaceColor','none','EdgeColor','m');
            h62.BinEdges = h62.BinEdges + displacement;
            hold on
            xline(45,':b','LineWidth',2)
            xlabel('theta_{kB0}'); ylabel('PDF');
            title(['(',mark_lst(i_freq),') Freq = ',num2str(round(freq_sub,3)),' Hz'])
            set(gca,'FontSize',FontSize);
        end
        %     legend('Outside','Inside');
        sgtitle(case_dir,'FontSize',FontSize*2);
        text(0,-0.15,stamp);
        if save_or_not == 1
            saveas(gcf, fullfile(data_dir, 'theta_k_B0.png'));
        end
        %% calculate mean value
        for i_freq = 1 : freq_num
            if i_freq <= length(freq_arr)
                freq_lst(i_case,i_freq) = freq_arr(i_freq);
                mean_inside_lst(i_case,i_freq) = mean(theta_inside(i_freq,:));
                mean_outside_lst(i_case,i_freq) = mean(theta_outside(i_freq,:));
                cm_inside_lst(i_case,i_freq) = hcs.central_moment(theta_inside(i_freq,:),90,2);
                cm_outside_lst(i_case,i_freq) = hcs.central_moment(theta_outside(i_freq,:),90,2);
            end
        end
    end
    mean_delta_lst = mean_inside_lst - mean_outside_lst;
    cm_delta_lst = cm_inside_lst - cm_outside_lst;
    mean_delta_sign = sign(mean_delta_lst);
    cm_delta_sign = sign(cm_delta_lst);
    if save_or_not == 1
        hcs.ensure_directory(cfg.statistics_root);
        freq_arr_comp = importdata(fullfile(work_dir, case_dir_lst(1,:), 'freq.csv'));
        writematrix([freq_arr_comp.';mean_delta_sign], fullfile(cfg.statistics_root, 'theta_k_B0_mean_delta_sign.csv'));
        writematrix([freq_arr_comp.';cm_delta_sign], fullfile(cfg.statistics_root, 'theta_k_B0_cm_delta_sign.csv'));
    end
elseif slt_freq == 1
    freq_slt = 0.1;
    %% plot histogram of select frequency
    fig = figure();
    FontSize = 12;%7
    LineWidth = 2;
    m_color = [1,0,1];
    k_color = [0,0,0];
    set(fig,'defaultAxesColorOrder',[k_color;m_color]);
    displacement = 0;
    mark_lst = ['a','b','c','d','e','f','g','h','i','j','k','l'];
    for i_case = 1 : case_num
        case_dir = case_dir_lst(i_case,:);
        data_dir = fullfile(work_dir, case_dir);
        stat_dir = cfg.statistics_root;
        %% import data
        freq_arr = importdata(fullfile(data_dir, 'freq.csv'));
        theta_inside = importdata(fullfile(data_dir, 'theta_k_B0_inside.csv'));
        theta_outside = importdata(fullfile(data_dir, 'theta_k_B0_outside.csv'));
        %% plot cc(|B|,Np); [require freq < 0.5 Hz]
        subplot(3,4,i_case)
        [index_sub, freq_sub] = hcs.nearest_frequency_index( ...
            freq_arr, freq_slt);
        yyaxis left
        h1 = histogram(theta_outside(index_sub,:),'BinLimits',[0,90],'NumBins',20,'Normalization','pdf','LineWidth',1,'FaceColor','none','EdgeColor','k');
        ylabel('PDF(outside)');
        hold on
        yyaxis right
        h2 = histogram(theta_inside(index_sub,:),'BinLimits',[0,90],'NumBins',20,'Normalization','pdf','LineWidth',1,'FaceColor','none','EdgeColor','m');
        h2.BinEdges = h2.BinEdges + displacement;
        ylabel('PDF(inside)');
        hold on
        xline(45,':b','LineWidth',1)
        xlabel('$\theta_{\rm kB_0}$ [deg.]','interpreter','latex');
        title(['(',mark_lst(i_case),') case ',num2str(i_case)])
        set(gca,'Xcolor','b','FontSize',FontSize,'LineWidth',LineWidth,'TickDir','out','XminorTick','on');
        %     legend('Outside','Inside');
    end
    sgtitle(['$\theta_{\rm kB_0}$ distribution at ',num2str(round(freq_sub,2)),' Hz'],'FontSize',FontSize*2,'interpreter','latex');
    text(0,-0.01,stamp);
    if save_or_not == 1
        hcs.ensure_directory(stat_dir);
        saveas(gcf, fullfile(stat_dir, ...
            ['theta_k_B0_', num2str(round(freq_sub,2)), '_Hz.png']));
    end
end
