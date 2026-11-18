%CONFIGURE_LOCAL.EXAMPLE Configure data access for this MATLAB session.
% Copy to configure_local.m and replace these paths with your local folders.
% The private copy is ignored by Git; never put credentials in either file.
setenv('HCS_PSP_DATA_ROOT', 'D:\data\PSP');
setenv('HCS_ANALYSIS_ROOT', 'D:\results\HCS_MR_exhaust_waves\cases');
setenv('HCS_SAVE_OUTPUTS', 'false'); % Set true to write derived CSV/PNG files.
