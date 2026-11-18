% STATISTICS_OF_VPH_DIV_VA Compare phase speed to local Alfven speed.
% Requires time x period phase speeds in km/s and the raw PSP CDF products.
% Magnetic field is in nT and density in cm^-3 before the SI conversion.
% The historical slt_freq=0 default processes statistical case 1 only.

clear; close all;
project_root = fileparts(fileparts(mfilename('fullpath')));
addpath(project_root);
cfg = hcs.default_config();
physical = hcs.constants();
events = hcs.case_catalog();
events = events(hcs.statistics_case_order());
stamp = 'plotted by statistics\_of\_Vph\_div\_Va.m';
save_or_not = cfg.save_outputs;
slt_freq = 0;
%% select case
work_dir = cfg.analysis_root;
case_num = numel(events);
case_dir_lst = char({events.id});
%% select frequency
freq_num = 16;
freq_lst = zeros(case_num,freq_num);
%% analyses
if slt_freq == 0
    %% analyze case by case
    for i_case = 1 : 1%case_num
        case_dir = case_dir_lst(i_case,:);
        data_dir = fullfile(work_dir, case_dir);
        %% import data
        period_arr = importdata(fullfile(data_dir, 'period.csv'));
        Vph_inside_arr = importdata(fullfile(data_dir, 'Vphase_inside.csv'));
        Vph_outside_arr = importdata(fullfile(data_dir, 'Vphase_outside.csv'));
        Vph_inside = Vph_inside_arr'; % size: 16*points
        Vph_outside = Vph_outside_arr'; % size: 16*points
        [nTime_inside,~] = size(Vph_inside_arr);
        [nTime_outside,~] = size(Vph_outside_arr);
        period = period_arr';
        freq_arr = 1./period; % size: 1*16
        freq_slt = [0.10,0.20,0.30,0.40,0.50,0.60]; % 0.20 0.23
        mark_lst = ['a','b','c','d','f','g'];
        %% import PSP data
        event = events(i_case);
        epochs = hcs.event_epochs(event);
        psp_dir = fullfile(cfg.psp_data_root, sprintf('Encounter %d', event.encounter));
        case_day = event.day;
        exht_beg_epoch = epochs.exhaust_begin;
        exht_end_epoch = epochs.exhaust_end;
        back_beg_epoch = epochs.background_begin;
        back_end_epoch = epochs.background_end;

        fld_list = ['00';'06';'12';'18'];
        fld_file = ['psp_fld_l2_mag_rtn_',case_day,fld_list(1,:),'_v02.cdf'];
        fld_dir = fullfile(psp_dir, fld_file);
        fld_info = spdfcdfinfo(fld_dir);
        % extract data
        fld_epoch = spdfcdfread(fld_dir,'Variables','epoch_mag_RTN');
        Brtn = spdfcdfread(fld_dir,'Variables','psp_fld_l2_mag_RTN');
        for i_fld = 2 : length(fld_list)
            fld_file_sub = ['psp_fld_l2_mag_rtn_',case_day,fld_list(i_fld,:),'_v02.cdf'];
            fld_dir_sub = fullfile(psp_dir, fld_file_sub);
            fld_epoch_sub = spdfcdfread(fld_dir_sub,'Variables','epoch_mag_RTN');
            Brtn_sub = spdfcdfread(fld_dir_sub,'Variables','psp_fld_l2_mag_RTN');
            % joint data
            fld_epoch = cat(1,fld_epoch,fld_epoch_sub);
            Brtn = cat(1,Brtn,Brtn_sub);
        end

        % spc data
        spc_file = ['psp_swp_spc_l3i_',case_day,'_v02.cdf'];
        spc_dir = fullfile(psp_dir, spc_file);
        spc_info = spdfcdfinfo(spc_dir);
        spc_epoch = spdfcdfread(spc_dir,'Variables','Epoch');
        Np_spc = spdfcdfread(spc_dir,'Variables','np_moment');

        % spi data
        spi_file = ['psp_swp_spi_sf00_l3_mom_inst_',case_day,'_v03.cdf'];
        spi_dir = fullfile(psp_dir, spi_file);
        spi_info = spdfcdfinfo(spi_dir);
        spi_epoch = spdfcdfread(spi_dir,'Variables','Epoch');
        Np_spi = spdfcdfread(spi_dir,'Variables','DENS');
        %% select spc or spi
        if strcmp(event.plasma_source, 'spc')
            VEpoch = spc_epoch; Np = Np_spc;
        elseif strcmp(event.plasma_source, 'spi')
            VEpoch = spi_epoch; Np = Np_spi;
        end
        %% emliminate bad points
        Brtn(abs(Brtn)>1e3)=nan;
        Np(Np<0)=nan;
        %% calculate for inside
        std_epoch_inside = linspace(exht_beg_epoch - exht_beg_epoch, exht_end_epoch - exht_beg_epoch, nTime_inside);
        Brtn_interp_inside = zeros(nTime_inside,3);
        Np_interp_inside = zeros(nTime_inside,1);
        for i_col = 1:3
            Brtn_interp_inside(:,i_col) = interp1(fld_epoch - exht_beg_epoch,Brtn(:,i_col),std_epoch_inside,'pchip');
        end
        Np_interp_inside(:,1) = interp1(VEpoch - exht_beg_epoch,Np,std_epoch_inside,'pchip');
        Br_interp_inside = Brtn_interp_inside(:,1);
        Bt_interp_inside = Brtn_interp_inside(:,2);
        Bn_interp_inside = Brtn_interp_inside(:,3);
        B_mod_interp_inside = sqrt(Br_interp_inside.^2 + Bt_interp_inside.^2 + Bn_interp_inside.^2);
        % calculate Va
        Va_interp_inside = B_mod_interp_inside ./ sqrt( ...
            physical.mu0_si .* physical.proton_mass_kg .* Np_interp_inside) ...
            * physical.nt_cm3_to_alfven_kms;
        Vph_div_Va_inside = Vph_inside_arr./Va_interp_inside;
        %% calculate for outside
        std_epoch_outside = linspace(back_beg_epoch - back_beg_epoch, back_end_epoch - back_beg_epoch, nTime_outside);
        Brtn_interp_outside = zeros(nTime_outside,3);
        Np_interp_outside = zeros(nTime_outside,1);
        for i_col = 1:3
            Brtn_interp_outside(:,i_col) = interp1(fld_epoch - back_beg_epoch,Brtn(:,i_col),std_epoch_outside,'pchip');
        end
        Np_interp_outside(:,1) = interp1(VEpoch - back_beg_epoch,Np,std_epoch_outside,'pchip');
        Br_interp_outside = Brtn_interp_outside(:,1);
        Bt_interp_outside = Brtn_interp_outside(:,2);
        Bn_interp_outside = Brtn_interp_outside(:,3);
        B_mod_interp_outside = sqrt(Br_interp_outside.^2 + Bt_interp_outside.^2 + Bn_interp_outside.^2);
        % calculate Va
        Va_interp_outside = B_mod_interp_outside ./ sqrt( ...
            physical.mu0_si .* physical.proton_mass_kg .* Np_interp_outside) ...
            * physical.nt_cm3_to_alfven_kms;
        Vph_div_Va_outside = Vph_outside_arr./Va_interp_outside;
        %% plot Vph_div_Va histogram
        figure();
        FontSize = 12;
        displacement = 0;

        for i_freq = 1 : 6
            subplot(2,3,i_freq)
            [index_sub, freq_sub] = hcs.nearest_frequency_index( ...
                freq_arr, freq_slt(i_freq));
            h11 = histogram(Vph_div_Va_outside(index_sub,:),'BinLimits',[0,2],'NumBins',18,'Normalization','pdf','LineWidth',2,'FaceColor','none','EdgeColor','m');
            hold on
            h12 = histogram(Vph_div_Va_inside(index_sub,:),'BinLimits',[0,2],'NumBins',18,'Normalization','pdf','LineWidth',2,'FaceColor','none','EdgeColor','k');
            h12.BinEdges = h12.BinEdges + displacement; % take displacement to distinguish edges
            hold on
            xline(1,':b','LineWidth',2)
            xlabel('Vph/Va'); ylabel('PDF');
            title(['(',mark_lst(i_freq),') Freq = ',num2str(round(freq_sub,3)),' Hz'])
            set(gca,'FontSize',FontSize);
        end

        %     legend('Outside','Inside');
        sgtitle(case_dir,'FontSize',FontSize*2);
        text(0,-0.005,stamp);
        if save_or_not == 1
            saveas(gcf, fullfile(data_dir, 'Vph_div_Va.png'));
        end
        %% plot Vph_div_Va pcolor
        figure();
        subplot(2,1,1);
        p1 = pcolor(std_epoch_inside,freq_arr,Vph_div_Va_inside.');
        set(p1,'LineStyle','none');
        colorbar; colormap jet;
        set(gca,'Ycolor','k');
        subplot(2,1,2);
        p2 = pcolor(std_epoch_outside,freq_arr,Vph_div_Va_outside.');
        set(p2,'LineStyle','none');
        colorbar; colormap jet;
        set(gca,'Ycolor','m');
    end
elseif slt_freq == 1
    freq_slt = 0.1;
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
        period_arr = importdata(fullfile(data_dir, 'period.csv'));
        Vph_inside_arr = importdata(fullfile(data_dir, 'Vphase_inside.csv'));
        Vph_outside_arr = importdata(fullfile(data_dir, 'Vphase_outside.csv'));
        Vph_inside = Vph_inside_arr'; % size: 16*points
        Vph_outside = Vph_outside_arr'; % size: 16*points
        [nTime_inside,~] = size(Vph_inside_arr);
        [nTime_outside,~] = size(Vph_outside_arr);
        period = period_arr';
        freq_arr = 1./period; % size: 1*16
        %% import PSP data
        event = events(i_case);
        epochs = hcs.event_epochs(event);
        psp_dir = fullfile(cfg.psp_data_root, sprintf('Encounter %d', event.encounter));
        case_day = event.day;
        exht_beg_epoch = epochs.exhaust_begin;
        exht_end_epoch = epochs.exhaust_end;
        back_beg_epoch = epochs.background_begin;
        back_end_epoch = epochs.background_end;

        fld_list = ['00';'06';'12';'18'];
        fld_file = ['psp_fld_l2_mag_rtn_',case_day,fld_list(1,:),'_v02.cdf'];
        fld_dir = fullfile(psp_dir, fld_file);
        fld_info = spdfcdfinfo(fld_dir);
        % extract data
        fld_epoch = spdfcdfread(fld_dir,'Variables','epoch_mag_RTN');
        Brtn = spdfcdfread(fld_dir,'Variables','psp_fld_l2_mag_RTN');
        for i_fld = 2 : length(fld_list)
            fld_file_sub = ['psp_fld_l2_mag_rtn_',case_day,fld_list(i_fld,:),'_v02.cdf'];
            fld_dir_sub = fullfile(psp_dir, fld_file_sub);
            fld_epoch_sub = spdfcdfread(fld_dir_sub,'Variables','epoch_mag_RTN');
            Brtn_sub = spdfcdfread(fld_dir_sub,'Variables','psp_fld_l2_mag_RTN');
            % joint data
            fld_epoch = cat(1,fld_epoch,fld_epoch_sub);
            Brtn = cat(1,Brtn,Brtn_sub);
        end

        % spc data
        spc_file = ['psp_swp_spc_l3i_',case_day,'_v02.cdf'];
        spc_dir = fullfile(psp_dir, spc_file);
        spc_info = spdfcdfinfo(spc_dir);
        spc_epoch = spdfcdfread(spc_dir,'Variables','Epoch');
        Np_spc = spdfcdfread(spc_dir,'Variables','np_moment');

        % spi data
        spi_file = ['psp_swp_spi_sf00_l3_mom_inst_',case_day,'_v03.cdf'];
        spi_dir = fullfile(psp_dir, spi_file);
        spi_info = spdfcdfinfo(spi_dir);
        spi_epoch = spdfcdfread(spi_dir,'Variables','Epoch');
        Np_spi = spdfcdfread(spi_dir,'Variables','DENS');
        %% select spc or spi
        if strcmp(event.plasma_source, 'spc')
            VEpoch = spc_epoch; Np = Np_spc;
        elseif strcmp(event.plasma_source, 'spi')
            VEpoch = spi_epoch; Np = Np_spi;
        end
        %% emliminate bad points
        Brtn(abs(Brtn)>1e3)=nan;
        Np(Np<0)=nan;
        %% calculate for inside
        std_epoch_inside = linspace(exht_beg_epoch - exht_beg_epoch, exht_end_epoch - exht_beg_epoch, nTime_inside);
        Brtn_interp_inside = zeros(nTime_inside,3);
        Np_interp_inside = zeros(nTime_inside,1);
        for i_col = 1:3
            Brtn_interp_inside(:,i_col) = interp1(fld_epoch - exht_beg_epoch,Brtn(:,i_col),std_epoch_inside,'pchip');
        end
        Np_interp_inside(:,1) = interp1(VEpoch - exht_beg_epoch,Np,std_epoch_inside,'pchip');
        Br_interp_inside = Brtn_interp_inside(:,1);
        Bt_interp_inside = Brtn_interp_inside(:,2);
        Bn_interp_inside = Brtn_interp_inside(:,3);
        B_mod_interp_inside = sqrt(Br_interp_inside.^2 + Bt_interp_inside.^2 + Bn_interp_inside.^2);
        % calculate Va
        Va_interp_inside = B_mod_interp_inside ./ sqrt( ...
            physical.mu0_si .* physical.proton_mass_kg .* Np_interp_inside) ...
            * physical.nt_cm3_to_alfven_kms;
        Vph_div_Va_inside = Vph_inside_arr./Va_interp_inside;
        %% calculate for outside
        std_epoch_outside = linspace(back_beg_epoch - back_beg_epoch, back_end_epoch - back_beg_epoch, nTime_outside);
        Brtn_interp_outside = zeros(nTime_outside,3);
        Np_interp_outside = zeros(nTime_outside,1);
        for i_col = 1:3
            Brtn_interp_outside(:,i_col) = interp1(fld_epoch - back_beg_epoch,Brtn(:,i_col),std_epoch_outside,'pchip');
        end
        Np_interp_outside(:,1) = interp1(VEpoch - back_beg_epoch,Np,std_epoch_outside,'pchip');
        Br_interp_outside = Brtn_interp_outside(:,1);
        Bt_interp_outside = Brtn_interp_outside(:,2);
        Bn_interp_outside = Brtn_interp_outside(:,3);
        B_mod_interp_outside = sqrt(Br_interp_outside.^2 + Bt_interp_outside.^2 + Bn_interp_outside.^2);
        % calculate Va
        Va_interp_outside = B_mod_interp_outside ./ sqrt( ...
            physical.mu0_si .* physical.proton_mass_kg .* Np_interp_outside) ...
            * physical.nt_cm3_to_alfven_kms;
        Vph_div_Va_outside = Vph_outside_arr./Va_interp_outside;
        %% plot cc(|B|,Np); [require freq < 0.5 Hz]
        subplot(3,4,i_case)
        [index_sub, freq_sub] = hcs.nearest_frequency_index( ...
            freq_arr, freq_slt);
        h1 = histogram(Vph_div_Va_outside(index_sub,:),'BinLimits',[0,2],'NumBins',20,'Normalization','pdf','LineWidth',1,'FaceColor','none','EdgeColor','m');
        hold on
        h2 = histogram(Vph_div_Va_inside(index_sub,:),'BinLimits',[0,2],'NumBins',20,'Normalization','pdf','LineWidth',1,'FaceColor','none','EdgeColor','k');
        h2.BinEdges = h2.BinEdges + displacement;
        hold on
        xline(1,':b','LineWidth',1)
        xlabel('Vph/Va'); ylabel('PDF');
        title(['(',mark_lst(i_case),') case ',num2str(i_case)])
        set(gca,'FontSize',FontSize);
        %     legend('Outside','Inside');
    end
    sgtitle(['Vph/Va distribution at ',num2str(round(freq_sub,3)),' Hz'],'FontSize',FontSize*2);
    text(0,-0.15,stamp);
    if save_or_not == 1
        hcs.ensure_directory(stat_dir);
        saveas(gcf, fullfile(stat_dir, ['Vph_div_Va_', num2str(round(freq_sub,3)), '_Hz.png']));
    end
end
