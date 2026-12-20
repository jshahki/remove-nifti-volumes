function remove_initial_volumes(input_file, num_volumes_to_remove)
% Remove the first X volumes and overwrite the original NIfTI file.

    fprintf('Processing: %s\n', input_file);

    % Read original NIfTI
    nii = niftiinfo(input_file);
    data = niftiread(nii);

    if ndims(data) ~= 4
        error('Expected a 4D NIfTI file: %s', input_file);
    end

    n_volumes = size(data, 4);

    if num_volumes_to_remove < 0 || ...
            num_volumes_to_remove >= n_volumes
        error('Invalid number of volumes to remove.');
    end

    % Remove initial volumes
    data = data(:, :, :, num_volumes_to_remove+1:end);

    % Update metadata
    nii.ImageSize = size(data);

    % Temporary output in the same directory
    temp_file = [input_file(1:end-7), '_temp.nii.gz'];

    % Write temporary file
    niftiwrite(data, temp_file, nii, 'Compressed', true);

    % Replace original file only after successful writing
    movefile(temp_file, input_file, 'f');

    fprintf('Overwritten: %s\n', input_file);
    fprintf('Removed %d volumes. Remaining: %d\n', ...
        num_volumes_to_remove, size(data, 4));

end
