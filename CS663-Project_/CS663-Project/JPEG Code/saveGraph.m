function saveGraph(cellArray, fileID)
            
    for i = 1:numel(cellArray)
        if iscell(cellArray{i})
            fwrite(fileID, 1, 'uint8'); % 1 indicates node
            fwrite(fileID, 123, 'uint8'); %{
            %fprintf(fileID, 'CELL_START\n');  % Indicate a new cell array
            %n_start=sprintf('%02X', double('{'));
            %fprintf(fileID, n_start);
            saveGraph(cellArray{i}, fileID);
            fwrite(fileID, 1, 'uint8');   
            fwrite(fileID, 125, 'uint8'); %}
            %n_end=sprintf('%02X', double('}'));
            %fprintf(fileID, n_end);
            %fprintf(fileID, 'CELL_END\n');    % Indicate the end of the cell array
        else
            if(cellArray{i}<0)
                if(cellArray{i}<-128)
                    x=128;
                else
                x = 2^8 + cellArray{i}; % TAKE CARE TO INVERT WHILE DECOMPRRESSING
                end
                % if(cellArray{i}<-128)
                %     disp('over-flow')
                % end
            else
                x =cellArray{i};
            end
            fwrite(fileID, 2, 'uint8'); %2 symbol
            fwrite(fileID, x, 'uint8'); 
           

            %hexNum = sprintf('%X', x);  % Convert numeric to hex
            %fprintf(fileID, '%s', hexNum);   % Write the hex number to the file
            %fprintf(fileID, '%s\n', mat2str(cellArray{i}));
        end
    end
            
end


