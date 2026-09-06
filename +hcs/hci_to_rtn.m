function [r_component, t_component, n_component] = hci_to_rtn( ...
    x_hci, y_hci, z_hci, spacecraft_x, spacecraft_y, spacecraft_z)
%HCI_TO_RTN Rotate HCI vectors into the spacecraft-centered RTN frame.

sample_count = numel(x_hci);
xyz_rtn = zeros(sample_count, 3);
z_hci_axis = [0, 0, 1];

for i_sample = 1:sample_count
    radial = [spacecraft_x(i_sample), spacecraft_y(i_sample), ...
        spacecraft_z(i_sample)];
    if norm(radial) ~= 0
        radial = radial / norm(radial);
    end

    tangential = cross(z_hci_axis, radial);
    if norm(tangential) ~= 0
        tangential = tangential / norm(tangential);
    end

    normal = cross(radial, tangential);
    if norm(normal) ~= 0
        normal = normal / norm(normal);
    end

    rotation = [radial; tangential; normal];
    xyz_rtn(i_sample, :) = rotation * ...
        [x_hci(i_sample); y_hci(i_sample); z_hci(i_sample)];
end

r_component = xyz_rtn(:, 1);
t_component = xyz_rtn(:, 2);
n_component = xyz_rtn(:, 3);
end
