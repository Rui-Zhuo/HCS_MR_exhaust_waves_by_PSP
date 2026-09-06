function moment = central_moment(values, center, order)
%CENTRAL_MOMENT Calculate a sample moment about a specified center.

n = numel(values);
if n < 2
    error('hcs:central_moment:InsufficientData', ...
        'At least two values are required.');
end
moment = sum((values - center).^order) / (n - 1);
end
