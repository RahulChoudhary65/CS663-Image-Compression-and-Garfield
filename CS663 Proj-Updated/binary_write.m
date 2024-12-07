function binary_write(huffmanEncodedData,fileID)
    numBits = length(huffmanEncodedData);
    if mod(numBits, 8) ~= 0
        huffmanEncodedData = [huffmanEncodedData, repmat('0', 1, 8 - mod(numBits, 8))];  % Pad with zeros
    end

    % Convert the binary string to bytes
    numBytes = length(huffmanEncodedData) / 8;
    byteArray = zeros(1, numBytes, 'uint8');  % Preallocate the array

    for i = 1:numBytes
        byteString = huffmanEncodedData((i-1)*8 + 1:i*8);  % Get 8 bits
        byteArray(i) = bin2dec(byteString);   % Convert to decimal
        fwrite( fileID,byteArray(i),'uint8');
    end

    % Check if the file opened successfully
    %if fileID == -1
    %    error('File could not be opened. Check the filename or path.');
    %end
end
% 
% % Open the binary file for reading
% fileID = fopen('huffmanEncodedData.bin', 'rb');
% 
% % Read the byte data
% byteData = fread(fileID, inf, 'uint8');
% 
% % Close the file
% fclose(fileID);
% 
% % Convert bytes back to binary string
% binaryStringRead = '';
% for i = 1:length(byteData)
%     binaryStringRead = [binaryStringRead, dec2bin(byteData(i), 8)];  % Convert to 8-bit binary
% end
% 
% % Display the read binary string
% disp('Read binary string from file:');
% disp(binaryStringRead);
