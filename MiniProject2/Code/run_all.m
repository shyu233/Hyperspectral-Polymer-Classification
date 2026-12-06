%% RUN_ALL  -- runs the whole pipeline in order (Tasks 1-8).
clear; clc; close all;
steps = {'run_01_inspect_data', 'run_02_prepare_data', 'run_03_check_datastores', ...
         'run_04_experiments', 'run_05_train_final_cnn', 'run_06_evaluate_final', ...
         'run_07_demo_unseen_image'};
for i = 1:numel(steps)
    fprintf('\n######## %s ########\n', steps{i});
    run(steps{i});
    close all;
end
fprintf('\nAll steps finished. Next: export_report_tables, write the report, make_submission_zip.\n');