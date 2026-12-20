
function remove_initial_volumes(input_file, output_file, num_volumes_to_remove)
% Remove the first X volumes from a 4D NIfTI file.
%
% Usage:
%   remove_initial_volumes(input_file, output_file, X)

    fprintf('Processing: %s\n', input_file);

    % Read NIfTI data
    nii = niftiinfo(input_file);
    data = niftiread(nii);

    % Check dimensionality
    if ndims(data) ~= 4
        error('Expected a 4D NIfTI file: %s', input_file);
    end

    n_volumes = size(data, 4);

    if num_volumes_to_remove < 0 || ...
            num_volumes_to_remove >= n_volumes
        error('Invalid number of volumes to remove (%d). File has %d volumes.', ...
            num_volumes_to_remove, n_volumes);
    end

    % Remove the first X volumes
    data = data(:, :, :, num_volumes_to_remove+1:end);

    % Update NIfTI metadata
    nii.ImageSize = size(data);

    % Update 4D volume dimension in metadata
    nii.PixelDimensions(4) = nii.PixelDimensions(4);

    % Write output
    niftiwrite(data, output_file, nii, 'Compressed', true);

    fprintf('Completed: %s\n', output_file);
    fprintf('Removed %d volumes. Remaining: %d\n', ...
        num_volumes_to_remove, size(data, 4));

end
