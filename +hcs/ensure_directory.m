function ensure_directory(path_value)
%ENSURE_DIRECTORY Create an output directory when it does not exist.

if ~isfolder(path_value)
    mkdir(path_value);
end
end
