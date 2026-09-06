function tests = test_core
%TEST_CORE Unit tests for portable analysis helpers.

tests = functiontests(localfunctions);
end

function setupOnce(test_case)
project_root = fileparts(fileparts(mfilename('fullpath')));
addpath(project_root);
test_case.TestData.project_root = project_root;
end

function test_case_catalog(test_case)
events = hcs.case_catalog();
verifyEqual(test_case, numel(events), 12);
verifyEqual(test_case, numel(unique({events.id})), 12);
verifyEqual(test_case, events(10).id, '20210429-2');
end

function test_event_epochs(test_case)
event = hcs.case_catalog();
epochs = hcs.event_epochs(event(10));
verifyGreaterThan(test_case, epochs.exhaust_end, epochs.exhaust_begin);
verifyGreaterThan(test_case, epochs.background_end, epochs.background_begin);
end

function test_nearest_frequency(test_case)
[index, frequency] = hcs.nearest_frequency_index([0.05, 0.11, 0.2], 0.1);
verifyEqual(test_case, index, 2);
verifyEqual(test_case, frequency, 0.11, 'AbsTol', eps);
end

function test_central_moment(test_case)
actual = hcs.central_moment([0, 1, 2], 1, 2);
verifyEqual(test_case, actual, 1, 'AbsTol', eps);
end

function test_hci_to_rtn(test_case)
[r_value, t_value, n_value] = hcs.hci_to_rtn(1, 2, 3, 1, 0, 0);
verifyEqual(test_case, [r_value, t_value, n_value], [1, 2, 3], ...
    'AbsTol', eps);
end
