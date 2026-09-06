function cfg = default_config()
%DEFAULT_CONFIG Return portable paths and analysis defaults.

project_root = fileparts(fileparts(mfilename('fullpath')));

cfg.project_root = project_root;
cfg.psp_data_root = getenv_or_default( ...
    'HCS_PSP_DATA_ROOT', fullfile(project_root, 'data', 'PSP'));
cfg.analysis_root = getenv_or_default( ...
    'HCS_ANALYSIS_ROOT', fullfile(project_root, 'outputs', 'cases'));
cfg.statistics_root = fullfile(cfg.analysis_root, 'statistics');
cfg.sampling_interval_seconds = 0.5;
cfg.analysis_frequency_limits_hz = [0.01, 1.0];
cfg.save_outputs = parse_boolean(getenv('HCS_SAVE_OUTPUTS'), false);
end

function value = parse_boolean(text, default_value)
if isempty(text)
    value = default_value;
    return
end
value = any(strcmpi(strtrim(text), {'1', 'true', 'yes', 'on'}));
end

function value = getenv_or_default(name, default_value)
value = getenv(name);
if isempty(value)
    value = default_value;
end
end
