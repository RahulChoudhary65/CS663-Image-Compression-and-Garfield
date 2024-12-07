currentDir = pwd;
% Specify the folder name
folderName = 'Demo_Images'; 
% Construct the full path to the folder
folderPath = fullfile(currentDir, folderName);
% Get a list of all image files in the folder
imageFiles = dir(fullfile(folderPath, '*.bmp'));
n_images = length(imageFiles);


compression_qualities = 10:10:100; % Quality factor range (1 to 100)

% saving as jpeg

for i=1:length(compression_qualities) 
end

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
        img_rgb=img;
        
        
        img = rgb2ycbcr(img);
        for j = 1:length(compression_qualities)
            quality_factor = compression_qualities(j);

            imwrite(uint8(img_rgb), strcat('output_image_',num2str(i),'_',num2str(quality_factor),'.jpg'), 'Quality', quality_factor);

            rec_img = zeros(rows_new,cols_new,3);
        % Compress the image 
        for k=1:3 % for each channel
            img_k =double(img(:,:,k));

            comp_filename = strcat(num2str(i*100+j),'_',num2str(k),'.bin');
            compress_image(img_k, quality_factor,comp_filename,k-1);
            % Decompress the .bin file
            decompressed_image = decompress_data(comp_filename,k-1);
            rec_img(:,:,k) =decompressed_image;
             % Calculate RMSE
            % rmse_values(i,j,k) = sqrt(sum((img_k(:) - decompressed_image(:)).^2) / num_pixels);
            % 
            % % Calculate BBP (Bits per Pixel)
            % file_info = dir(comp_filename); 
            % file_size = file_info.bytes;  
            % compressed_size =  file_size*8;   
            % bbp_values(i, j,k) = compressed_size / num_pixels;

        end
         figure(1);
        imwrite( uint8(ycbcr2rgb(uint8(rec_img))), strcat('compr_img',num2str(i),'_',num2str(quality_factor),'.jpg'), 'Quality', quality_factor);
 
        imshow(ycbcr2rgb(uint8(rec_img)));
        clf;
        end


end





% % Average RMSE and BBP across all images
% mean_rmse_y = mean(rmse_values(:,:,1), 1); 
% mean_rmse_Cb = mean(rmse_values(:,:,2), 1); 
% mean_rmse_Cr = mean(rmse_values(:,:,3), 1); 
% 
% mean_bbp_Y = mean(bbp_values(:,:,1), 1);
% mean_bbp_Cb = mean(bbp_values(:,:,2), 1);
% mean_bbp_Cr = mean(bbp_values(:,:,3), 1);
% 
% % Plot RMSE vs Quality Factor
% figure;
% plot(compression_qualities, mean_rmse_y, 'r', 'LineWidth', 2, "DisplayName",'Y');
% hold on;
% plot(compression_qualities, mean_rmse_Cb, 'g', 'LineWidth', 2,"DisplayName","Cb");
% %hold on;
% plot(compression_qualities, mean_rmse_Cr, 'b', 'LineWidth', 2,"DisplayName","Cr");
% hold off;
% xlabel('JPEG Quality Factor');
% ylabel('RMSE');
% title('RMSE vs. JPEG Quality Factor');
% grid on;
% legend show;
% 
% % Plot BBP vs Quality Factor
% figure;
% plot(compression_qualities, mean_bbp_Y, 'r', 'LineWidth', 2, "DisplayName",'Y');
% hold on;
% plot(compression_qualities, mean_bbp_Cb, 'g', 'LineWidth', 2, "DisplayName",'Cb');
% 
% %hold on;
% plot(compression_qualities, mean_bbp_Cr, 'b', 'LineWidth', 2, "DisplayName",'Cr');
% hold off;
% xlabel('JPEG Quality Factor');
% ylabel('BBP (Bits per Pixel)');
% title('BBP vs. JPEG Quality Factor');
% grid on;
% legend show;

function ycbcr = rgb2ycbcr(rgb)
    % Ensure the RGB values are in the range [0, 255]
    R = double(rgb(:,:,1));
    G = double(rgb(:,:,2));
    B = double(rgb(:,:,3));
    
    % Perform the RGB to YCbCr conversion
    Y = 0.299 * R + 0.587 * G + 0.114 * B;
    Cb = -0.1687 * R - 0.3313 * G + 0.5 * B + 128;
    Cr = 0.5 * R - 0.4194 * G - 0.0818 * B + 128;
    
    % Combine the Y, Cb, and Cr channels into one output
    ycbcr = cat(3, Y, Cb, Cr);
end

function rgb = ycbcr2rgb(ycbcr)
    % Extract Y, Cb, Cr channels
    Y = double(ycbcr(:,:,1));
    Cb = double(ycbcr(:,:,2));
    Cr = double(ycbcr(:,:,3));
    
    % Perform the YCbCr to RGB conversion
    R = Y + 1.402 * (Cr - 128);
    G = Y - 0.344136 * (Cb - 128) - 0.714136 * (Cr - 128);
    B = Y + 1.772 * (Cb - 128);
    
    % Clip the values to the range [0, 255]
    R = uint8(min(max(R, 0), 255));
    G = uint8(min(max(G, 0), 255));
    B = uint8(min(max(B, 0), 255));
    
    % Combine the RGB channels into one output
    rgb = cat(3, R, G, B);
end