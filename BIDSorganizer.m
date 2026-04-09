% %% making BIDS formatted folders
% 
% sub=input("sub=");
% ses=input("ses=");
% skipT1=input("skipT1? No=0 Yes=1");
% 
% taskname=input("task name?", 's');
% 
% scantype={'anat','func','fmap'};
% 
% olddir1=pwd;
% mkdir('data');
% cd data
% mkdir('BIDS');
% cd BIDS
% 
% %dataset_description.json
% dd.Name='Objectopy'; %%YOU MAY WANT TO CHANGE THIS
% dd.BIDSVersion = '1.9.0'; 
% writestruct(dd,'dataset_description.json');
% 
% if sub<10
%     sub_dir=['sub-0',num2str(sub)];
% else
%     sub_dir=['sub-',num2str(sub)];
% end
% mkdir(sub_dir);
% cd(sub_dir);
% olddir2=pwd;
% 
% for sesID=ses
% 
%     if sesID<10
%         ses_dir=['ses-0',num2str(sesID)];
%     else
%         ses_dir=['ses-',num2str(sesID)];
%     end
%     mkdir(ses_dir);
%     cd(ses_dir);
% 
%     for type=1:length(scantype)
%         mkdir(scantype{type});
%     end
%     cd(olddir2);
% end
% 
% cd(olddir1);
% 
% 
% %% re-naming and moving files
% if sub<10
%     sub=['sub-0',num2str(sub)];
% else
%     sub=['sub-',num2str(sub)];
% end
% if sesID<10
%     ses=['ses-0',num2str(sesID)];
% else
%     ses=['ses-',num2str(sesID)];
% end
% 
% %anat
% if skipT1==0
%     % MP2RAGE processing
%     T1_files_nii = dir(fullfile('*T1*.nii'));
%     T1_files_json = dir(fullfile('*T1*.json'));
% 
%     for i = 1:length(T1_files_nii)
%         oldName = T1_files_nii(i).name;
%         [~, name, ext] = fileparts(oldName);
% 
%         % remove dots from base name
%         newName = strrep(name, '.','');
%         newNiiName = [newName, '.nii'];
% 
%         % store
%         T1_files_nii(i).newname = newNiiName;
%         T1_files_nii(i).newfullpath = fullfile(newNiiName);
% 
%         % rename .nii
%         oldNiiPath = fullfile(oldName);
%         if ~strcmp(oldName, newNiiName)
%             movefile(oldNiiPath, T1_files_nii(i).newfullpath);
%             fprintf('Renamed: %s -> %s\n', oldName, newNiiName);
%         end
%     end
% 
%     for i = 1:length(T1_files_json)
%         oldName = T1_files_json(i).name;
%         [~, name, ext] = fileparts(oldName);
% 
%         % remove dots from base name
%         newName = strrep(name, '.','');
%         newNiiName = [newName, '.json'];
% 
%         % store
%         T1_files_json(i).newname = newNiiName;
%         T1_files_json(i).newfullpath = fullfile(newNiiName);
% 
%         % rename .json
%         oldNiiPath = fullfile(oldName);
%         if ~strcmp(oldName, newNiiName)
%             movefile(oldNiiPath, T1_files_json(i).newfullpath);
%             fprintf('Renamed: %s -> %s\n', oldName, newNiiName);
%         end
%     end
% 
%     T1_order = {'INV1', 'INV2', 'UNI', 'UNI-DEN'};
%     MP2RAGE.filenameUNI=T1_files_nii(find(strcmp(T1_order, 'UNI'))).newname; % standard MP2RAGE T1w image
%     MP2RAGE.filenameINV1=T1_files_nii(find(strcmp(T1_order, 'INV1'))).newname; % inversion time 1
%     MP2RAGE.filenameINV2=T1_files_nii(find(strcmp(T1_order, 'INV2'))).newname; % inversion time 2
%     MP2RAGE.filenameOUT='T1w.nii';
% 
%     disp({T1_files_nii.name}')
%     disp({T1_files_nii.newname}')
%     disp(length(T1_files_nii))
% 
%     niifilename=T1_files_nii(find(strcmp(T1_order, 'UNI-DEN'))).newname; % UNI-DEN image
% 
%     jsonfilename=T1_files_json(find(strcmp(T1_order, 'UNI-DEN'))).newname;
% 
%     destination=['data/BIDS/',sub,'/',ses,'/anat/',sub,'_',ses,'_T1w.nii'];
%     copyfile(niifilename,destination);
%     destination=['data/BIDS/',sub,'/',ses,'/anat/',sub,'_',ses,'_T1w.json'];
%     copyfile(jsonfilename,destination);
% end
% 
% %func
% BOLD_files_nii = dir(fullfile('*RUN*.nii'));
% % extract trailing numbers and sort files
% file_names = {BOLD_files_nii.name};
% nums = zeros(size(file_names));
% 
% for i = 1:length(file_names)
%     % extract numeric suffix using regex
%     tokens = regexp(file_names{i}, '_([0-9]+)\.nii$', 'tokens');
%     if ~isempty(tokens)
%         nums(i) = str2double(tokens{1}{1});
%     else
%         nums(i) = NaN;  % if no match
%     end
% end
% 
% % remove NaNs
% valid = ~isnan(nums);
% BOLD_files_nii = BOLD_files_nii(valid);
% nums = nums(valid);
% 
% % sort by extracted number
% [~, sort_idx] = sort(nums);
% BOLD_files_nii = BOLD_files_nii(sort_idx);
% 
% BOLD_files_json = dir(fullfile('*RUN*.json'));
% % same sorting for json files
% file_names = {BOLD_files_json.name};
% nums = zeros(size(file_names));
% 
% for i = 1:length(file_names)
%     tokens = regexp(file_names{i}, '_([0-9]+)\.json$', 'tokens');
%     if ~isempty(tokens)
%         nums(i) = str2double(tokens{1}{1});
%     else
%         nums(i) = NaN;
%     end
% end
% 
% valid = ~isnan(nums);
% BOLD_files_json = BOLD_files_json(valid);
% nums = nums(valid);
% 
% [~, sort_idx] = sort(nums);
% BOLD_files_json = BOLD_files_json(sort_idx);
% 
% for i=1:length(BOLD_files_nii)
%     niifilename=BOLD_files_nii(i).name;
%     jsonfilename=BOLD_files_json(i).name;
% 
%     if i<10
%         run=['run-0',num2str(i)];
%     else
%         run=['run-',num2str(i)];
%     end
% 
%     destination=['data/BIDS/',sub,'/',ses,'/func/',sub,'_',ses,'_task-',taskname,'_',run,'_bold.nii'];
%     copyfile(niifilename,destination);
%     destination=['data/BIDS/',sub,'/',ses,'/func/',sub,'_',ses,'_task-',taskname,'_',run,'_bold.json'];
%     copyfile(jsonfilename,destination);
% end
% 
% 
% 
% %fmap
% AP_files_nii = dir(fullfile('*AP*.nii'));
% % extract trailing numbers and sort
% file_names = {AP_files_nii.name};
% nums = zeros(size(file_names));
% 
% for i = 1:length(file_names)
%     % extract numeric suffix
%     tokens = regexp(file_names{i}, '_([0-9]+)\.nii$', 'tokens');
%     if ~isempty(tokens)
%         nums(i) = str2double(tokens{1}{1});
%     else
%         nums(i) = NaN;
%     end
% end
% 
% valid = ~isnan(nums);
% AP_files_nii = AP_files_nii(valid);
% nums = nums(valid);
% 
% [~, sort_idx] = sort(nums);
% AP_files_nii = AP_files_nii(sort_idx);
% 
% AP_files_json = dir(fullfile('*AP*.json')); % same sorting for json
% file_names = {AP_files_json.name};
% nums = zeros(size(file_names));
% 
% for i = 1:length(file_names)
%     tokens = regexp(file_names{i}, '_([0-9]+)\.json$', 'tokens');
%     if ~isempty(tokens)
%         nums(i) = str2double(tokens{1}{1});
%     else
%         nums(i) = NaN;
%     end
% end
% 
% valid = ~isnan(nums);
% AP_files_json = AP_files_json(valid);
% nums = nums(valid);
% 
% [~, sort_idx] = sort(nums);
% AP_files_json = AP_files_json(sort_idx);
% 
% for i=1:length(AP_files_nii)
%     niifilename=AP_files_nii(i).name;
%     jsonfilename=AP_files_json(i).name;
% 
%     if i<10
%         run=['run-0',num2str(i)];
%     else
%         run=['run-',num2str(i)];
%     end
% 
%     % update IntendedFor field
%     str=readstruct(jsonfilename);
%     str.IntendedFor=[ses,'/func/',sub,'_',ses,'_task-',taskname,'_',run,'_bold.nii'];
%     writestruct(str,jsonfilename);
% 
%     destination=['data/BIDS/',sub,'/',ses,'/fmap/',sub,'_',ses,'_dir-AP_',run,'_epi.nii'];
%     copyfile(niifilename,destination);
%     destination=['data/BIDS/',sub,'/',ses,'/fmap/',sub,'_',ses,'_dir-AP_',run,'_epi.json'];
%     copyfile(jsonfilename,destination);
% end
% 
% PA_files_nii = dir(fullfile('*PA_T*.nii'));
% % extract trailing numbers and sort
% file_names = {PA_files_nii.name};
% nums = zeros(size(file_names));
% 
% for i = 1:length(file_names)
%     tokens = regexp(file_names{i}, '_([0-9]+)\.nii$', 'tokens');
%     if ~isempty(tokens)
%         nums(i) = str2double(tokens{1}{1});
%     else
%         nums(i) = NaN;
%     end
% end
% 
% valid = ~isnan(nums);
% PA_files_nii = PA_files_nii(valid);
% nums = nums(valid);
% 
% [~, sort_idx] = sort(nums);
% PA_files_nii = PA_files_nii(sort_idx);
% 
% PA_files_json = dir(fullfile('*PA_T*.json')); % same sorting for json
% file_names = {PA_files_json.name};
% nums = zeros(size(file_names));
% 
% for i = 1:length(file_names)
%     tokens = regexp(file_names{i}, '_([0-9]+)\.json$', 'tokens');
%     if ~isempty(tokens)
%         nums(i) = str2double(tokens{1}{1});
%     else
%         nums(i) = NaN;
%     end
% end
% 
% valid = ~isnan(nums);
% PA_files_json = PA_files_json(valid);
% nums = nums(valid);
% 
% [~, sort_idx] = sort(nums);
% PA_files_json = PA_files_json(sort_idx);
% 
% for i=1:length(PA_files_nii)
%     niifilename=PA_files_nii(i).name;
%     jsonfilename=PA_files_json(i).name;
% 
%     if i<10
%         run=['run-0',num2str(i)];
%     else
%         run=['run-',num2str(i)];
%     end
% 
%     % update IntendedFor field
%     str=readstruct(jsonfilename);
%     str.IntendedFor=[ses,'/func/',sub,'_',ses,'_task-',taskname,'_',run,'_bold.nii'];
%     writestruct(str,jsonfilename);
% 
%     destination=['data/BIDS/',sub,'/',ses,'/fmap/',sub,'_',ses,'_dir-PA_',run,'_epi.nii'];
%     copyfile(niifilename,destination);
%     destination=['data/BIDS/',sub,'/',ses,'/fmap/',sub,'_',ses,'_dir-PA_',run,'_epi.json'];
%     copyfile(jsonfilename,destination);
% end


%% making BIDS formatted folders

sub=input("sub=");
ses=input("ses=");
skipT1=input("skipT1? No=0 Yes=1");

taskname=input("task name? ", 's');

scantype={'anat','func','fmap'};

% define fmap-to-func mapping
% example:
% fmap 1 -> func runs 1,2,3
% fmap 2 -> func runs 4,5,6
% fmap_to_func = {
%     [1,2]
%     [3,4]
%     [5,6]
% };
fmap_to_func = {
    [1,2,3]
    [4,5,6]
    [7,8,9]
    [10,11,12]
    [13,14]
};

olddir1=pwd;
mkdir('data');
cd data
mkdir('BIDS');
cd BIDS

%dataset_description.json
dd.Name='Objectopy'; %% YOU MAY WANT TO CHANGE THIS
dd.BIDSVersion = '1.9.0'; 
writestruct(dd,'dataset_description.json');

if sub<10
    sub_dir=['sub-0',num2str(sub)];
else
    sub_dir=['sub-',num2str(sub)];
end
mkdir(sub_dir);
cd(sub_dir);
olddir2=pwd;

for sesID=ses

    if sesID<10
        ses_dir=['ses-0',num2str(sesID)];
    else
        ses_dir=['ses-',num2str(sesID)];
    end
    mkdir(ses_dir);
    cd(ses_dir);

    for type=1:length(scantype)
        mkdir(scantype{type});
    end
    cd(olddir2);
end

cd(olddir1);


%% re-naming and moving files
if sub<10
    sub=['sub-0',num2str(sub)];
else
    sub=['sub-',num2str(sub)];
end
if sesID<10
    ses=['ses-0',num2str(sesID)];
else
    ses=['ses-',num2str(sesID)];
end

%anat
if skipT1==0
    % MP2RAGE processing
    T1_files_nii = dir(fullfile('*T1*.nii'));
    T1_files_json = dir(fullfile('*T1*.json'));

    for i = 1:length(T1_files_nii)
        oldName = T1_files_nii(i).name;
        [~, name, ext] = fileparts(oldName);

        % remove dots from base name
        newName = strrep(name, '.','');
        newNiiName = [newName, '.nii'];

        % store
        T1_files_nii(i).newname = newNiiName;
        T1_files_nii(i).newfullpath = fullfile(newNiiName);

        % rename .nii
        oldNiiPath = fullfile(oldName);
        if ~strcmp(oldName, newNiiName)
            movefile(oldNiiPath, T1_files_nii(i).newfullpath);
            fprintf('Renamed: %s -> %s\n', oldName, newNiiName);
        end
    end

    for i = 1:length(T1_files_json)
        oldName = T1_files_json(i).name;
        [~, name, ext] = fileparts(oldName);

        % remove dots from base name
        newName = strrep(name, '.','');
        newNiiName = [newName, '.json'];

        % store
        T1_files_json(i).newname = newNiiName;
        T1_files_json(i).newfullpath = fullfile(newNiiName);

        % rename .json
        oldNiiPath = fullfile(oldName);
        if ~strcmp(oldName, newNiiName)
            movefile(oldNiiPath, T1_files_json(i).newfullpath);
            fprintf('Renamed: %s -> %s\n', oldName, newNiiName);
        end
    end

    T1_order = {'INV1', 'INV2', 'UNI', 'UNI-DEN'};
    MP2RAGE.filenameUNI=T1_files_nii(find(strcmp(T1_order, 'UNI'))).newname; % standard MP2RAGE T1w image
    MP2RAGE.filenameINV1=T1_files_nii(find(strcmp(T1_order, 'INV1'))).newname; % inversion time 1
    MP2RAGE.filenameINV2=T1_files_nii(find(strcmp(T1_order, 'INV2'))).newname; % inversion time 2
    MP2RAGE.filenameOUT='T1w.nii';

    disp({T1_files_nii.name}')
    disp({T1_files_nii.newname}')
    disp(length(T1_files_nii))

    niifilename=T1_files_nii(find(strcmp(T1_order, 'UNI-DEN'))).newname; % UNI-DEN image
    jsonfilename=T1_files_json(find(strcmp(T1_order, 'UNI-DEN'))).newname;
    
    destination=['data/BIDS/',sub,'/',ses,'/anat/',sub,'_',ses,'_T1w.nii'];
    copyfile(niifilename,destination);
    destination=['data/BIDS/',sub,'/',ses,'/anat/',sub,'_',ses,'_T1w.json'];
    copyfile(jsonfilename,destination);
end

%func
BOLD_files_nii = dir(fullfile('*RUN*.nii'));
% extract trailing numbers and sort files
file_names = {BOLD_files_nii.name};
nums = zeros(size(file_names));

for i = 1:length(file_names)
    % extract numeric suffix using regex
    tokens = regexp(file_names{i}, '_([0-9]+)\.nii$', 'tokens');
    if ~isempty(tokens)
        nums(i) = str2double(tokens{1}{1});
    else
        nums(i) = NaN;  % if no match
    end
end

% remove NaNs
valid = ~isnan(nums);
BOLD_files_nii = BOLD_files_nii(valid);
nums = nums(valid);

% sort by extracted number
[~, sort_idx] = sort(nums);
BOLD_files_nii = BOLD_files_nii(sort_idx);

BOLD_files_json = dir(fullfile('*RUN*.json'));
% same sorting for json files
file_names = {BOLD_files_json.name};
nums = zeros(size(file_names));

for i = 1:length(file_names)
    tokens = regexp(file_names{i}, '_([0-9]+)\.json$', 'tokens');
    if ~isempty(tokens)
        nums(i) = str2double(tokens{1}{1});
    else
        nums(i) = NaN;
    end
end

valid = ~isnan(nums);
BOLD_files_json = BOLD_files_json(valid);
nums = nums(valid);

[~, sort_idx] = sort(nums);
BOLD_files_json = BOLD_files_json(sort_idx);

for i=1:length(BOLD_files_nii)
    niifilename=BOLD_files_nii(i).name;
    jsonfilename=BOLD_files_json(i).name;

    if i<10
        run=['run-0',num2str(i)];
    else
        run=['run-',num2str(i)];
    end

    destination=['data/BIDS/',sub,'/',ses,'/func/',sub,'_',ses,'_task-',taskname,'_',run,'_bold.nii'];
    copyfile(niifilename,destination);
    destination=['data/BIDS/',sub,'/',ses,'/func/',sub,'_',ses,'_task-',taskname,'_',run,'_bold.json'];
    copyfile(jsonfilename,destination);
end



%fmap
AP_files_nii = dir(fullfile('*AP*.nii'));
% extract trailing numbers and sort
file_names = {AP_files_nii.name};
nums = zeros(size(file_names));

for i = 1:length(file_names)
    % extract numeric suffix
    tokens = regexp(file_names{i}, '_([0-9]+)\.nii$', 'tokens');
    if ~isempty(tokens)
        nums(i) = str2double(tokens{1}{1});
    else
        nums(i) = NaN;
    end
end

valid = ~isnan(nums);
AP_files_nii = AP_files_nii(valid);
nums = nums(valid);

[~, sort_idx] = sort(nums);
AP_files_nii = AP_files_nii(sort_idx);

AP_files_json = dir(fullfile('*AP*.json')); % same sorting for json
file_names = {AP_files_json.name};
nums = zeros(size(file_names));

for i = 1:length(file_names)
    tokens = regexp(file_names{i}, '_([0-9]+)\.json$', 'tokens');
    if ~isempty(tokens)
        nums(i) = str2double(tokens{1}{1});
    else
        nums(i) = NaN;
    end
end

valid = ~isnan(nums);
AP_files_json = AP_files_json(valid);
nums = nums(valid);

[~, sort_idx] = sort(nums);
AP_files_json = AP_files_json(sort_idx);

if length(AP_files_nii) > length(fmap_to_func)
    error('AP fmap count exceeds the length of fmap_to_func.');
end

for i=1:length(AP_files_nii)
    niifilename=AP_files_nii(i).name;
    jsonfilename=AP_files_json(i).name;

    if i<10
        run=['run-0',num2str(i)];
    else
        run=['run-',num2str(i)];
    end

    % update IntendedFor field using flexible mapping
    str=readstruct(jsonfilename);

    func_runs = fmap_to_func{i};
    intended_for = cell(1,length(func_runs));

    for j=1:length(func_runs)
        r = func_runs(j);

        if r<10
            func_run=['run-0',num2str(r)];
        else
            func_run=['run-',num2str(r)];
        end

        intended_for{j}=[ses,'/func/',sub,'_',ses,'_task-',taskname,'_',func_run,'_bold.nii'];
    end

    str.IntendedFor=intended_for;
    writestruct(str,jsonfilename);

    destination=['data/BIDS/',sub,'/',ses,'/fmap/',sub,'_',ses,'_dir-AP_',run,'_epi.nii'];
    copyfile(niifilename,destination);
    destination=['data/BIDS/',sub,'/',ses,'/fmap/',sub,'_',ses,'_dir-AP_',run,'_epi.json'];
    copyfile(jsonfilename,destination);
end

PA_files_nii = dir(fullfile('*PA_T*.nii'));
% extract trailing numbers and sort
file_names = {PA_files_nii.name};
nums = zeros(size(file_names));

for i = 1:length(file_names)
    tokens = regexp(file_names{i}, '_([0-9]+)\.nii$', 'tokens');
    if ~isempty(tokens)
        nums(i) = str2double(tokens{1}{1});
    else
        nums(i) = NaN;
    end
end

valid = ~isnan(nums);
PA_files_nii = PA_files_nii(valid);
nums = nums(valid);

[~, sort_idx] = sort(nums);
PA_files_nii = PA_files_nii(sort_idx);

PA_files_json = dir(fullfile('*PA_T*.json')); % same sorting for json
file_names = {PA_files_json.name};
nums = zeros(size(file_names));

for i = 1:length(file_names)
    tokens = regexp(file_names{i}, '_([0-9]+)\.json$', 'tokens');
    if ~isempty(tokens)
        nums(i) = str2double(tokens{1}{1});
    else
        nums(i) = NaN;
    end
end

valid = ~isnan(nums);
PA_files_json = PA_files_json(valid);
nums = nums(valid);

[~, sort_idx] = sort(nums);
PA_files_json = PA_files_json(sort_idx);

if length(PA_files_nii) > length(fmap_to_func)
    error('PA fmap count exceeds the length of fmap_to_func.');
end

for i=1:length(PA_files_nii)
    niifilename=PA_files_nii(i).name;
    jsonfilename=PA_files_json(i).name;

    if i<10
        run=['run-0',num2str(i)];
    else
        run=['run-',num2str(i)];
    end

    % update IntendedFor field using flexible mapping
    str=readstruct(jsonfilename);

    func_runs = fmap_to_func{i};
    intended_for = cell(1,length(func_runs));

    for j=1:length(func_runs)
        r = func_runs(j);

        if r<10
            func_run=['run-0',num2str(r)];
        else
            func_run=['run-',num2str(r)];
        end

        intended_for{j}=[ses,'/func/',sub,'_',ses,'_task-',taskname,'_',func_run,'_bold.nii'];
    end

    str.IntendedFor=intended_for;
    writestruct(str,jsonfilename);

    destination=['data/BIDS/',sub,'/',ses,'/fmap/',sub,'_',ses,'_dir-PA_',run,'_epi.nii'];
    copyfile(niifilename,destination);
    destination=['data/BIDS/',sub,'/',ses,'/fmap/',sub,'_',ses,'_dir-PA_',run,'_epi.json'];
    copyfile(jsonfilename,destination);
end