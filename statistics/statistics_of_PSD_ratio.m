% STATISTICS_OF_PSD_RATIO Compare parallel/trace magnetic power fractions.
% Input matrices are frequency x time; the power ratio is dimensionless.
% slt_freq=0 makes per-event plots; slt_freq=1 compares all catalog events.

clear; close all;
project_root = fileparts(fileparts(mfilename('fullpath')));
addpath(project_root);
cfg = hcs.default_config();
events = hcs.case_catalog();
events = events(hcs.statistics_case_order());
stamp = 'plotted by statistics\_of\_PSD\_ratio.m';
save_or_not = cfg.save_outputs;
slt_freq = 1;
%% select case
work_dir = cfg.analysis_root;
case_num = numel(events);
case_dir_lst = char({events.id});
%% select frequency
freq_num = 67;
freq_lst = zeros(case_num,freq_num);
mean_inside_lst = zeros(case_num,freq_num); % mean value of inside PSD(B_para)/PSD(B_trace) distribution
mean_outside_lst = zeros(case_num,freq_num); % mean value of outside PSD(B_para)/PSD(B_trace) distribution
%% analyses
if slt_freq == 0
    %% analyze case by case
    for i_case = 1 : case_num
        case_dir = case_dir_lst(i_case,:);
        data_dir = fullfile(work_dir, case_dir);
        %% import data
        freq_arr = importdata(fullfile(data_dir, 'freq.csv'));
        PSD_ratio_inside = importdata(fullfile(data_dir, 'PSD_ratio_inside.csv'));
        PSD_ratio_outside = importdata(fullfile(data_dir, 'PSD_ratio_outside.csv'));
        freq_slt = [0.01,0.05,0.10,0.15,0.20,0.25];
        mark_lst = ['a','b','c','d','f','g'];
        %% plot cc(|B|,Np); [require freq < 0.5 Hz]
        figure();
        FontSize = 10;
        displacement = 0;

        for i_freq = 1 : 6
            subplot(2,3,i_freq)
            [index_sub, freq_sub] = hcs.nearest_frequency_index( ...
                freq_arr, freq_slt(i_freq));
            h61 = histogram(PSD_ratio_outside(index_sub,:),'BinLimits',[0,1],'NumBins',20,'Normalization','pdf','LineWidth',2,'FaceColor','none','EdgeColor','k');
            hold on
            h62 = histogram(PSD_ratio_inside(index_sub,:),'BinLimits',[0,1],'NumBins',20,'Normalization','pdf','LineWidth',2,'FaceColor','none','EdgeColor','m');
            h62.BinEdges = h62.BinEdges + displacement;
            hold on
            xline(0.5,':b','LineWidth',2)
            xlabel('$$\frac{{\rm PSD}({\rm B}_{\parallel})}{{\rm PSD}({\rm B}_{trace})}$','interpreter','latex'); ylabel('PDF');
            title(['(',mark_lst(i_freq),') Freq = ',num2str(round(freq_sub,3)),' Hz'])
            set(gca,'FontSize',FontSize);
        end
        %     legend('Outside','Inside');
        sgtitle(case_dir,'FontSize',FontSize*2);
        text(0,-5,stamp);
        if save_or_not == 1
            saveas(gcf, fullfile(data_dir, 'PSD_ratio.png'));
        end
        %% calculate mean value
        for i_freq = 1 : freq_num
            if i_freq <= length(freq_arr)
                freq_lst(i_case,i_freq) = freq_arr(i_freq);
                mean_inside_lst(i_case,i_freq) = mean(PSD_ratio_inside(i_freq,:));
                mean_outside_lst(i_case,i_freq) = mean(PSD_ratio_outside(i_freq,:));
            end
        end
    end
    mean_delta_lst = mean_inside_lst - mean_outside_lst;
    mean_delta_sign = sign(mean_delta_lst);
    if save_or_not == 1
        hcs.ensure_directory(cfg.statistics_root);
        freq_arr_comp = importdata(fullfile(work_dir, case_dir_lst(1,:), 'freq.csv'));
        writematrix([freq_arr_comp.';mean_delta_sign], fullfile(cfg.statistics_root, 'PSD_ratio_mean_delta_sign.csv'));
    end
elseif slt_freq == 1
    freq_slt = 0.1;
    %% plot histogram of select frequency
    fig = figure();
    FontSize = 14;%7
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
        PSD_ratio_inside = importdata(fullfile(data_dir, 'PSD_ratio_inside.csv'));
        PSD_ratio_outside = importdata(fullfile(data_dir, 'PSD_ratio_outside.csv'));
        %% plot cc(|B|,Np); [require freq < 0.5 Hz]
        subplot(3,4,i_case);
        [index_sub, freq_sub] = hcs.nearest_frequency_index( ...
            freq_arr, freq_slt);
        yyaxis left
        h1 = histogram(PSD_ratio_outside(index_sub,:),'BinLimits',[0,1],'NumBins',20,'Normalization','pdf','LineWidth',1,'FaceColor','none','EdgeColor','k');
        ylabel('PDF(outside)');
        hold on
        yyaxis right
        h2 = histogram(PSD_ratio_inside(index_sub,:),'BinLimits',[0,1],'NumBins',20,'Normalization','pdf','LineWidth',1,'FaceColor','none','EdgeColor','m');
        h2.BinEdges = h2.BinEdges + displacement;
        ylabel('PDF(inside)');
        hold on
        xline(0.5,':b','LineWidth',1)
        xlabel('$${\rm PSD}({\rm B}_{\parallel})/{\rm PSD}({\rm B}_{trace})$','interpreter','latex');
        title(['(',mark_lst(i_case),') case ',num2str(i_case)])
        set(gca,'Xcolor','b','FontSize',FontSize,'LineWidth',LineWidth,'TickDir','out','XminorTick','on');
        %     legend('Outside','Inside');
    end
%     sgtitle(['PSD(B_{para})/PSD(B_{trace}) distribution at ',num2str(round(freq_sub,2)),' Hz'],'FontSize',FontSize*2);
    sgtitle(['$${\rm PSD}({\rm B}_{\parallel})/{\rm PSD}({\rm B}_{trace})$ distribution at ',num2str(round(freq_sub,2)),' Hz'],'FontSize',FontSize*1.5,'interpreter','latex')
    text(0,-0.15,stamp);
    if save_or_not == 1
        hcs.ensure_directory(stat_dir);
        saveas(gcf, fullfile(stat_dir, ['PSD_ratio_', num2str(round(freq_sub,3)), '_Hz(norm).png']));
    end
end
