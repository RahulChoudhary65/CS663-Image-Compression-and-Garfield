function img_rec = decompress_data(fname,IsChromincance)

%% Load reverse zig zag matrix
S=load('zg_inv.mat');
zg_rev =S.zg_inv;
%% load Huffman Tables
% t1 =load("AC_TABLE.mat");
% AC_T = t1.Htable;
% AC_D= AC_T(:, end:-1:1);
% 
% t2 =load("DC_TABLE.mat");
% DC_T = t2.DC_Htable;
% DC_D= DC_T(:, end:-1:1);
%% Qunatization Matrix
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

%% extract strings according to RL,NBITS,CODE
fileID = fopen(fname, 'rb');
byteData = fread(fileID, inf, 'uint8');
fclose(fileID);

%% Image size
row = byteData(1)*256+byteData(2);
col = byteData(3)*256+byteData(4);
% Quality factor
quality_factor = byteData(5);
Q=(50/quality_factor)*Q_50;
Q(Q < 1) = 1;
dc_nbits =byteData(6);
ac_nbits =byteData(7);
dc_ony = byteData(8);
%% Retrieve HGraph for DC
[G_DC,next_index] = bytes_to_graph(byteData,9);
%% %% Retrieve HGraph for AC
[G_AC,next_ptr] = bytes_to_graph(byteData,next_index);
%% Huffman Decoding of Differential DC
% Get codes   byteData(next_ptr:end) 
% Get symbols  symb =huffman_decoder(G_DC,code);
nblocks = row*col/64; % no of 8x8 blocks . also no. of dc coeffs
binaryStringRead = '';

Binary_Hcode = byteData(next_ptr:end); % next_ptr = 5 when Huffman table is not appended
%fprintf("file: %s, qf:%d, size=%d\n",fname,quality_factor,length(byteData)-next_ptr)

for i = 1:length(Binary_Hcode)
    binaryStringRead = [binaryStringRead, dec2bin(Binary_Hcode(i), 8)];  % Convert to 8-bit binary
end
% Get each diff dc coeff
diff_dc_coeff =zeros(1,nblocks);
for i=1:nblocks
    nbits = bin2dec(binaryStringRead(1:dc_nbits));
    code =  binaryStringRead(dc_nbits+1:dc_nbits+nbits);
    % Get the symbol 

    diff_dc_coeff(1,i) = huffman_decoder(G_DC,code);
    %rowIndex = strcmp(G_DC.Code, code);
    %diff_dc_coeff(1,i)=G_DC.Symbol(rowIndex); %  
                        % huffman_decoder(G_DC,code);

    if(dc_ony==0)
        if(i>1)
            diff_dc_coeff(1,i)=diff_dc_coeff(1,i)+diff_dc_coeff(1,i-1);
        end
    end
    % data ready for next code
    binaryStringRead = binaryStringRead(dc_nbits+nbits+1:end);
end
% find the actual coeff by adding the pevious ones

% Decompressed image
img_rec = zeros(row,col);
m=1;n=1; % indices of blocks
%% Huffman Decode of AC coefficients

%dbg 
for i=1:nblocks
    % RL = 4bits, code len =4, code   : nz, nbits, code 
    %decoded =[]; % contains the huffman decoded and run length decoded data for block i
    decoded =[diff_dc_coeff(i)]; % DC at(0,0)

       
    
    while(length(decoded)<64) % until call data are decoded

        rl = binaryStringRead(1:4);
        zero_arr = zeros(1,bin2dec(rl));

        % if rl =(0,0) =>EOB.  if (15,0) 15 zeros

        nbits = bin2dec(binaryStringRead(5:5+ac_nbits-1));

        if(nbits==0)
            % zero rl => EOB
            if(strcmp(rl,'0000'))
                %remianing data =0; Go to next block
                decoded =[decoded, zeros(1,64-length(decoded))];
                %binaryStringRead = binaryStringRead(13:end);
            else
                if(strcmp(rl,'1111')) 
                %zero_arr =zeros(1,15); % insert 15 zeros before the next data
                    decoded =[decoded, zeros(1,15)];
                % Go to next data
                else
                    disp(rl);
                    disp('Debug here....')
                end
                
            end
            binaryStringRead = binaryStringRead(13:end);

          else

            code =  binaryStringRead(5+ac_nbits:5+ac_nbits+nbits-1);


            decoded = [decoded,zero_arr];
            % Get the symbol 
           
            ac_coeff=huffman_decoder(G_AC,code);
            %rowIndex = strcmp(AC_D.Code, code);
            %ac_coeff=AC_D.Symbol(rowIndex); %   

            decoded = [decoded,ac_coeff];
            % data ready for next code
            binaryStringRead = binaryStringRead(5+ac_nbits+nbits:end);
        end
    end
    


    % Reverse Zig Zag the block, then insert the correct prosition of
    % iamge, then IQ, IDCT,

    % Revers zig zag

    rv_zg_op = reshape(decoded(zg_rev),8,8);

    % Inverse Qunatization 
    Q_o = Q.*rv_zg_op;
    %IDCT2
    p_88=idct2(Q_o);
    %save as ith block
    img_rec(m:m+7,n:n+7) = p_88;
    if(n+8<col)
        n=n+8;
    else
        n=1;  % bolck in the next row
        m=m+8;
    end
    


end
    
        img_rec = img_rec+128;
    
end




%% Reverse of RLE

%% Reverse of ZIGZAG

%% mult by Q


%% IDCT2