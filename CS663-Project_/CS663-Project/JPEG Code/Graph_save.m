function saveCellArray(cellArray, fileID)
    for i = 1:numel(cellArray)
        if iscell(cellArray{i})
            fprintf(fileID, 'CELL_START\n');  % Indicate a new cell array
            saveCellArray(cellArray{i}, fileID);
            fprintf(fileID, 'CELL_END\n');    % Indicate the end of the cell array
        else
            fprintf(fileID, '%s\n', mat2str(cellArray{i}));
        end
    end
end

% Usage
fileID = fopen('myHuffmanGraph.txt', 'w');
saveCellArray(A{2}, fileID);
fclose(fileID);

%% 
function cellArray = loadCellArrayFromFile(fileID)
    cellArray = {};
    line = fgetl(fileID);
    i = 1;

    while ischar(line)
        if strcmp(line, 'CELL_START')
            cellArray{i} = loadCellArrayFromFile(fileID);  % Recursive call
        elseif strcmp(line, 'CELL_END')
            return;  % End of the current cell array
        else
            cellArray{i} = eval(line);  % Convert string back to original format
        end
        i = i + 1;
        line = fgetl(fileID);
    end
end

% Usage
fileID = fopen('myHuffmanGraph.txt', 'r');
myCellArray = loadCellArrayFromFile(fileID);
fclose(fileID);

