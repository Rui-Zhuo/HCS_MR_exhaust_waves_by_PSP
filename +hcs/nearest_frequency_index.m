function [index, frequency] = nearest_frequency_index(frequencies, target)
%NEAREST_FREQUENCY_INDEX Find the sample nearest to a target frequency.

[~, index] = min(abs(frequencies - target));
frequency = frequencies(index);
end
