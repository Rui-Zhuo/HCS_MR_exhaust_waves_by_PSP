% STATISTICS_OF_CC_B_N Compare magnetic-magnitude/density wavelet correlation.
% Input matrices are frequency x time; normalized correlation lies in [-1,1].
% Positive/negative values indicate in-phase/antiphase fluctuations.

clear; close all;
project_root = fileparts(fileparts(mfilename('fullpath')));
addpath(project_root);
cfg = hcs.default_config();
events = hcs.case_catalog();
events = events(hcs.statistics_case_order());
stamp = 'plotted by statistics\_of\_cc\_B\_N.m';
save_or_not = cfg.save_outputs;
slt_freq = 1;
%% select case
work_dir = cfg.analysis_root;
case_num = numel(events);
case_dir_lst = char({events.id});
%% select frequency
freq_num = 67;
freq_lst = zeros(case_num,freq_num);
mean_inside_lst = zeros(case_num,freq_num); % mean value of inside cc(|B|,Np) distribution
mean_outside_lst = zeros(case_num,freq_num); % mean value of outside cc(|B|,Np) distribution
cm_inside_lst = zeros(case_num,freq_num);
cm_outside_lst = zeros(case_num,freq_num);
%% analyses
if slt_freq == 0
    %% analyze case by case
    for i_case = 1 : case_num
        case_dir = case_dir_lst(i_case,:);
        data_dir = fullfile(work_dir, case_dir);
        %% import data
        freq_arr = importdata(fullfile(data_dir, 'freq.csv'));
        cc_inside = importdata(fullfile(data_dir, 'cc_inside.csv'));
        cc_outside = importdata(fullfile(data_dir, 'cc_outside.csv'));
        freq_slt = [0.01,0.05,0.10,0.15,0.20,0.25]; % 0.20 0.23
        mark_lst = ['a','b','c','d','f','g'];
        %% plot cc(|B|,Np); [require freq < 0.5 Hz]
        figure();
        FontSize = 12;
        displacement = 0;

        for i_freq = 1 : 6
            subplot(2,3,i_freq)
            [index_sub, freq_sub] = hcs.nearest_frequency_index( ...
                freq_arr, freq_slt(i_freq));
            h61 = histogram(cc_outside(index_sub,:),'BinLimits',[-1,1],'NumBins',20,'Normalization','pdf','LineWidth',2,'FaceColor','none','EdgeColor','m');
            hold on
            h62 = histogram(cc_inside(index_sub,:),'BinLimits',[-1,1],'NumBins',20,'Normalization','pdf','LineWidth',2,'FaceColor','none','EdgeColor','k');
            h62.BinEdges = h62.BinEdges + displacement;
            hold on
            xline(0,':b','LineWidth',2)
            xlabel('CC(|B|,N_p)'); ylabel('PDF');
            title(['(',mark_lst(i_freq),') Freq = ',num2str(round(freq_sub,3)),' Hz'])
            set(gca,'FontSize',FontSize);
        end
        %     legend('Outside','Inside');
        sgtitle(case_dir,'FontSize',FontSize*2);
        text(0,-2,stamp);
        if save_or_not == 1
            saveas(gcf, fullfile(data_dir, 'cc_B_Np.png'));
        end
        %% calculate mean value
        for i_freq = 1 : freq_num
            if i_freq <= length(freq_arr)
                freq_lst(i_case,i_freq) = freq_arr(i_freq);
                mean_inside_lst(i_case,i_freq) = mean(cc_inside(i_freq,:));
                mean_outside_lst(i_case,i_freq) = mean(cc_outside(i_freq,:));
                cm_inside_lst(i_case,i_freq) = hcs.central_moment(cc_inside(i_freq,:),1,2);
                cm_outside_lst(i_case,i_freq) = hcs.central_moment(cc_outside(i_freq,:),1,2);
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
        writematrix([freq_arr_comp.';mean_delta_sign], fullfile(cfg.statistics_root, 'cc_B_N_mean_delta_sign.csv'));
        writematrix([freq_arr_comp.';cm_delta_sign], fullfile(cfg.statistics_root, 'cc_B_N_cm_delta_sign.csv'));
    end
elseif slt_freq == 1
    freq_slt = 0.15;
    %% plot histogram of select frequency
    figure();
    FontSize = 7;
    displacement = 0;
    mark_lst = ['a','b','c','d','e','f','g','h','i','j','k','l'];
    for i_case = 1 : case_num
        case_dir = case_dir_lst(i_case,:);
        data_dir = fullfile(work_dir, case_dir);
        stat_dir = cfg.statistics_root;
        %% import data
        freq_arr = importdata(fullfile(data_dir, 'freq.csv'));
        cc_inside = importdata(fullfile(data_dir, 'cc_inside.csv'));
        cc_outside = importdata(fullfile(data_dir, 'cc_outside.csv'));
        %% plot cc(|B|,Np); [require freq < 0.5 Hz]
        subplot(3,4,i_case)
        [index_sub, freq_sub] = hcs.nearest_frequency_index( ...
            freq_arr, freq_slt);
        h1 = histogram(cc_outside(index_sub,:),'BinLimits',[-1,1],'NumBins',20,'Normalization','pdf','LineWidth',1,'FaceColor','none','EdgeColor','m');
        hold on
        h2 = histogram(cc_inside(index_sub,:),'BinLimits',[-1,1],'NumBins',20,'Normalization','pdf','LineWidth',1,'FaceColor','none','EdgeColor','k');
        h2.BinEdges = h2.BinEdges + displacement;
        hold on
        xline(0,':b','LineWidth',1)
        xlabel('CC(|B|,N_p)'); ylabel('PDF');
        title(['(',mark_lst(i_case),') case ',num2str(i_case)])
        set(gca,'FontSize',FontSize);
        %     legend('Outside','Inside');
    end
    sgtitle(['CC(|B|,N_p) distribution at ',num2str(round(freq_sub,3)),' Hz'],'FontSize',FontSize*2);
    text(0,-0.15,stamp);
    if save_or_not == 1
        hcs.ensure_directory(stat_dir);
        saveas(gcf, fullfile(stat_dir, ...
            ['cc_B_Np_', num2str(round(freq_sub,3)), '_Hz.png']));
    end
end
