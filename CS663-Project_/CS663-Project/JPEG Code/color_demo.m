currentDir = pwd;
% Specify the folder name
folderName = 'Color_Images'; 
% Construct the full path to the folder
folderPath = fullfile(currentDir, folderName);
% Get a list of all image files in the folder
imageFiles = dir(fullfile(folderPath, '*.png'));
n_images = length(imageFiles);


compression_qualities = 10:10:100; % Quality factor range (1 to 100)

% Initialize arrays to store RMSE and BBP values
rmse_values = zeros(n_images, length(compression_qualities),3);
bbp_values = zeros(n_images, length(compression_qualities),3);


for i = 1:n_images

        fileName = fullfile(folderPath, imageFiles(i).name);
        img = double(imread(fileName));
        [height, width,channels] = size(img);


        rows_new = floor(height/8) * 8;
        cols_new = floor(width/8) * 8;
        num_pixels = rows_new * cols_new;
        img = img(1:rows_new, 1:cols_new,:);
        
        
        for j = 1:length(compression_qualities)
        quality_factor = compression_qualities(j);
        
        % Compress the image 
        for k=1:3 % for each channel
            img_k =double(img(:,:,k));

            comp_filename = strcat(num2str(i*100+j),'_',num2str(k),'.bin');
            compress_image(img_k, quality_factor,comp_filename,k-1);
            % Decompress the .bin file
            decompressed_image = decompress_data(comp_filename,k-1);
        
             % Calculate RMSE
            rmse_values(i,j,k) = sqrt(sum((img_k(:) - decompressed_image(:)).^2) / num_pixels);
        
            % Calculate BBP (Bits per Pixel)
            file_info = dir(comp_filename); 
            file_size = file_info.bytes;  
            compressed_size =  file_size*8;   
            bbp_values(i, j,k) = compressed_size / num_pixels;

        end
        
        end


end



% Average RMSE and BBP across all images
mean_rmse_y = mean(rmse_values(:,:,1), 1); 
mean_rmse_Cb = mean(rmse_values(:,:,2), 1); 
mean_rmse_Cr = mean(rmse_values(:,:,3), 1); 

mean_bbp_Y = mean(bbp_values(:,:,1), 1);
mean_bbp_Cb = mean(bbp_values(:,:,2), 1);
mean_bbp_Cr = mean(bbp_values(:,:,3), 1);

% Plot RMSE vs Quality Factor
figure;
plot(compression_qualities, mean_rmse_y, 'r', 'LineWidth', 2, "DisplayName",'Y');
hold on;
plot(compression_qualities, mean_rmse_Cb, 'g', 'LineWidth', 2,"DisplayName","Cb");
%hold on;
plot(compression_qualities, mean_rmse_Cr, 'b', 'LineWidth', 2,"DisplayName","Cr");
hold off;
xlabel('JPEG Quality Factor');
ylabel('RMSE');
title('RMSE vs. JPEG Quality Factor');
grid on;
legend show;

% Plot BBP vs Quality Factor
figure;
plot(compression_qualities, mean_bbp_Y, 'r', 'LineWidth', 2, "DisplayName",'Y');
hold on;
plot(compression_qualities, mean_bbp_Cb, 'g', 'LineWidth', 2, "DisplayName",'Cb');

%hold on;
plot(compression_qualities, mean_bbp_Cr, 'b', 'LineWidth', 2, "DisplayName",'Cr');
hold off;
xlabel('JPEG Quality Factor');
ylabel('BBP (Bits per Pixel)');
title('BBP vs. JPEG Quality Factor');
grid on;
legend show;
