%STARTUP Make the project package and statistical scripts available in MATLAB.
% Run this file after changing to the repository directory. Data locations are
% read by hcs.default_config; no mission data are loaded by this setup step.
project_root = fileparts(mfilename('fullpath'));
addpath(project_root);
addpath(fullfile(project_root, 'statistics'));
clear project_root
