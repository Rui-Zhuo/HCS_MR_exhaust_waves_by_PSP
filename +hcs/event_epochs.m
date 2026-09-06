function epochs = event_epochs(event)
%EVENT_EPOCHS Convert an event's UTC strings to MATLAB serial dates.

epochs.plot_begin = parse_epoch(event.day, event.plot_begin);
epochs.plot_end = parse_epoch(event.day, event.plot_end);
epochs.exhaust_begin = parse_epoch(event.day, event.exhaust_begin);
epochs.exhaust_end = parse_epoch(event.day, event.exhaust_end);
epochs.background_begin = parse_epoch(event.day, event.background_begin);
epochs.background_end = parse_epoch(event.day, event.background_end);
end

function epoch = parse_epoch(day, time)
date_string = sprintf('%s-%s-%s %s', ...
    day(1:4), day(5:6), day(7:8), time);
epoch = datenum(date_string, 'yyyy-mm-dd HH:MM:SS'); %#ok<DATNM>
end
