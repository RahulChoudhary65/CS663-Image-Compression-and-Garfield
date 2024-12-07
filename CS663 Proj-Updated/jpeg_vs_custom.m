currentDir = pwd;
% Specify the folder name
folderName = 'Images'; % Change this to your desired folder name
% Construct the full path to the folder
folderPath = fullfile(currentDir, folderName);
% Get a list of all image files in the folder
imageFiles = dir(fullfile(folderPath, '*.bmp'));
n_images = length(imageFiles);
Q = [
    16, 11, 10, 16, 24, 40, 51, 61;
    12, 12, 14, 19, 26, 58, 60, 55;
    14, 13, 16, 24, 40, 57, 69, 56;
    14, 17, 22, 29, 51, 87, 80, 62;
    18, 22, 37, 56, 68, 109, 103, 77;
    24, 35, 55, 64, 81, 104, 113, 92;
    49, 64, 78, 87, 103, 121, 120, 101;
    72, 92, 95, 98, 112, 100, 103, 99
];

compression_qualities = 10:10:100; % Quality factor range (1 to 100)

% Initialize arrays to store RMSE and BBP values
rmse_values = zeros(n_images, length(compression_qualities));
bbp_values = zeros(n_images, length(compression_qualities));


for i = 1:n_images

        fileName = fullfile(folderPath, imageFiles(i).name);
        img = double(imread(fileName));
            % Get the size of the image
        [height, width,channels] = size(img);
        if(channels>1)
            %img = rgb2gray(img);
            img = 0.2989 * img(:,:,1) + 0.5870 * img(:,:,2) + 0.1140 * img(:,:,3);
            img = uint8(img);
        end
            
        % rejecting binary images
        if(length(unique(img))<10)
            continue;
        end

        rows_new = floor(height/8) * 8;
        cols_new = floor(width/8) * 8;
        num_pixels = rows_new * cols_new;
        img = img(1:rows_new, 1:cols_new);


        for j = 1:length(compression_qualities)
        quality_factor = compression_qualities(j);
       
        imwrite(uint8(img), strcat('output_image_gray_',num2str(quality_factor),'.jpg'), 'Quality', quality_factor);

        % Q_scaled = (50/quality_factor)*Q;
        % Q_scaled(Q_scaled < 1) = 1;
        
        % Compress the image 
        comp_filename = strcat(num2str(i*100+j),'.bin');
        compress_image(img, quality_factor,comp_filename,0);
        
        img =double(img);
        % Decompress the .bin file
        decompressed_image = decompress_data(comp_filename,0);
        if(j==8)
            imshow(uint8(decompressed_image))
        end
        % Calculate RMSE
        rmse_values(i, j) = sqrt(sum((img(:) - decompressed_image(:)).^2) / num_pixels);
        
        % Calculate BBP (Bits per Pixel)
        file_info = dir(comp_filename); 
        file_size = file_info.bytes;  
        compressed_size =  file_size*8;   
        bbp_values(i, j) = compressed_size / num_pixels;
        end


end



% Average RMSE and BBP across all images
mean_rmse = mean(rmse_values, 1); 
mean_bbp = mean(bbp_values, 1);

% Plot RMSE vs Quality Factor
figure;
plot(compression_qualities, mean_rmse, '-o', 'LineWidth', 2);
xlabel('JPEG Quality Factor');
ylabel('RMSE');
title('RMSE vs. JPEG Quality Factor');
grid on;

% Plot BBP vs Quality Factor
figure;
plot(compression_qualities, mean_bbp, '-o', 'LineWidth', 2);
xlabel('JPEG Quality Factor');
ylabel('BBP (Bits per Pixel)');
title('BBP vs. JPEG Quality Factor');
grid on;
