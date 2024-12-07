function compress_image(img,quality_factor,fname,IsChromincance)
zigzag_index= gen_zigzag_index(8,8);

img = img-128;

%img = imread("pexels-enginakyurt-1435517.jpg");
%img = double(rgb2gray(img))-128;
%img = double(imread("goi1.jpg"))-128;

% Resize the image to be a multiple of 8
 [rows, cols] = size(img);
 rows_new = floor(rows/8) * 8;
 cols_new = floor(cols/8) * 8;
 img = img(1:rows_new, 1:cols_new);

[M,N] = size(img);
dc_de =[]; % difference of DC coeff
RLE = []; % storing Run Length Encoder output
if(IsChromincance==0)
Q_50 = [
    16  11  10  16  24  40  51  61;
    12  12  14  19  26  58  60  55;
    14  13  16  24  40  57  69  56;
    14  17  22  29  51  87  80  62;
    18  22  37  56  68  109 103 77;
    24  35  55  64  81  104 113 92;
    49  64  78  87  103 121 120 101;
    72  92  95  98  112 100 103 99
];
else
Q_50 = [
    17, 18, 24, 47, 99, 99, 99, 99;
    18, 21, 26, 66, 99, 99, 99, 99;
    24, 26, 56, 99, 99, 99, 99, 99;
    47, 66, 99, 99, 99, 99, 99, 99;
    99, 99, 99, 99, 99, 99, 99, 99;
    99, 99, 99, 99, 99, 99, 99, 99;
    99, 99, 99, 99, 99, 99, 99, 99;
    99, 99, 99, 99, 99, 99, 99, 99;
];

end

Q = (50/quality_factor)*Q_50;
Q(Q < 1) = 1;

for i=1:8:M 
    for j=1:8:N
        patch_img = img(i:i+7,j:j+7); %8x8
        
        dct2_pi = dct2(patch_img);  %DCT
        
        q_dct2 = round(dct2_pi./Q); %Quantize
        zigzag_q = q_dct2(zigzag_index); % ZigZag
        
        dc_de =[dc_de,zigzag_q(1)]; % DC(k)
        
        %Run Length Encoding
        %(Run Length(No. of zeros before), size of HC, HC
        % Here we do : (Nz,value) , then it will  be repalced by triplet
        % after Huffman coding        
        
        RLE=[RLE;run_length_encoder(zigzag_q(2:end))]; %col1 = no. of z, col2 =value
        %RLE=[RLE;trle(zigzag_q(2:end))]; %col1 = no. of z, col2 =value
       
    end


end

    % a=min(dc_de);b=max(dc_de); c = min(RLE(:,2)); d= max(RLE(:,2));
    % fprintf("DC_RANG (%d,%d) : AC range(%d, %d) \n ",a,b,c,d);

dc_only = 0; %   Diff DC
dc_de(2:end) =dc_de(2:end)-dc_de(1:end-1); % differential encoding
dc_de = round(dc_de);
if(max(dc_de)>127 || min(dc_de)<-128)
    % scale by 2
    % a=min(dc_de);b=max(dc_de); c = min(RLE(:,2)); d= max(RLE(:,2));
    % fprintf("--------DC_RANG (%d,%d) : AC range(%d, %d) \n ",a,b,c,d);
    % t=      dc_de>127;
    % disp(sum(t));
    %dc_de =dc_de/2;
    dc_only =1;
    
    % Go without Differential encoding

    % inverse of dc_de: 
   
    for i=2:length(dc_de)
        dc_de(i)=dc_de(i)+dc_de(i-1);
    end



end

%%Dislay the ranges of DC and ac coeff

%% DPCM of DC coeffs
[DC_Htable,DC_Hgraph] = huffman_encoder(dc_de');
% determine no.of bits 
maxLen = max(cellfun(@length,DC_Htable.Code));
dc_nbits = floor(log2(maxLen))+1;% number of bits in the huffman code

%% Generate Huffman Table and Graph
[Htable,Hgraph] =huffman_encoder(nonzeros(RLE(:,2)));
% determine no.of bits 
maxLen = max(cellfun(@length,Htable.Code));
ac_nbits = floor(log2(maxLen))+1;% number of bits in the huffman code
%% Save the Tables and Graphs in the header
% Header : HxW,DC(Tables,Grpahs), AC(")
fileID = fopen(fname, 'wb'); %



fwrite(fileID, rows_new, 'uint16','ieee-be');
fwrite(fileID, cols_new, 'uint16','ieee-be'); % image size

%save Quality factor
fwrite(fileID, quality_factor, 'uint8');
%save nbits for dc and ac 
fwrite(fileID, dc_nbits, 'uint8');
fwrite(fileID, ac_nbits, 'uint8');
fwrite(fileID, dc_only, 'uint8');

saveGraph({DC_Hgraph},fileID); %save DC Huffman Grpah
saveGraph({Hgraph},fileID); % save AC Huffman Graph

%% Huffman Encoding of Differential DC coeffs
bin_array=[];
for i=1:length(dc_de)
        
        dc_hm_code = DC_Htable.Code{DC_Htable.Symbol == dc_de(1,i)};
        %No of bits for dchmcode
        bin_array=[bin_array,dec2bin(strlength(dc_hm_code),dc_nbits)]; %no of bits
        bin_array=[bin_array,dc_hm_code]; % code
    
end
% write bin_array to file
%% Huffman Encoding of AC coeffs (rlen,nbits,hcode)
for i=1:length(RLE(:,2))
    if(RLE(i,2)==0 ) % EOB  or (15,0,0)
        if(RLE(i,1)==0)
            bin_array=[bin_array,'000000000000'];
        else
            bin_array=[bin_array,'111100000000'];
        end
    else
        hm_code = Htable.Code{Htable.Symbol == RLE(i,2)};


        bin_array=[bin_array,dec2bin(RLE(i,1),4)];
        bin_array=[bin_array,dec2bin(strlength(hm_code),ac_nbits)];
        bin_array=[bin_array,hm_code];
    end
end

%%
 numBits = length(bin_array);
    if mod(numBits, 8) ~= 0
        bin_array = [bin_array, repmat('0', 1, 8 - mod(numBits, 8))];  % Pad with zeros
    end

    % Convert the binary string to bytes
    numBytes = length(bin_array) / 8;
    byteArray = zeros(1, numBytes, 'uint8');  % Preallocate the array

    for i = 1:numBytes
        byteString = bin_array((i-1)*8 + 1:i*8);  % Get 8 bits
        byteArray(i) = bin2dec(byteString);   % Convert to decimal
        fwrite( fileID,byteArray(i),'uint8');
    end


fclose(fileID);
end