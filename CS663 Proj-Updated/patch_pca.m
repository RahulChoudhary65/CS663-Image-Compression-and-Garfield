% Function to read all images from a given folder
function images = read_images_from_folder(folder_path)
    files = dir(fullfile(folder_path, '*.png')); % Read all jpg images
    num_images = length(files);
    images = cell(1, num_images);
    
    for i = 1:num_images
        img = imread(fullfile(folder_path, files(i).name));
        images{i} = img;
    end
end

% Function to convert images to YCbCr color space
function ycbcr_images = convert_to_ycbcr(images)
    num_images = length(images);
    ycbcr_images = cell(1, num_images);
    
    for i = 1:num_images
        ycbcr_images{i} = rgb2ycbcr(images{i});
    end
end

% Function to divide a channel into k x k blocks and reshape each block into a vector
function blocks = divide_into_blocks(channel, k)
    [rows, cols] = size(channel);
    num_blocks = (rows / k) * (cols / k); % Total number of blocks
    blocks = zeros(k*k, num_blocks);
    
    block_idx = 1;
    for i = 1:k:rows-k+1
        for j = 1:k:cols-k+1
            block = channel(i:i+k-1, j:j+k-1);
            blocks(:, block_idx) = block(:); % Convert block into a column vector
            block_idx = block_idx + 1;
        end
    end
end

% Function to form a data matrix X from blocks
function X = form_data_matrix(blocks)
    X = blocks; % The blocks matrix is already in the form we need
end

% Function to compute the eigen space using Singular Value Decomposition (SVD)
function [U, S, V] = compute_eigen_space(X)
    [U, S, V] = svd(X, 'econ'); % Compute SVD to get the eigenvectors
end

% Function to process all YCbCr channels across all images
function [U_y, U_cb, U_cr,Ymean,Cbmean,Crmean] = process_channels(ycbcr_images, k,nc_y,nc_ch)
    num_images = length(ycbcr_images);
    
    DY=[]; DCB =[]; DCR=[];
    
    for i = 1:num_images
        img = ycbcr_images{i};
        Y = img(:,:,1); % Y channel
        Cb = img(:,:,2); % Cb channel
        Cr = img(:,:,3); % Cr channel
        
        % Process Y channel
        blocks_y = divide_into_blocks(Y, k);
        X_y = form_data_matrix(blocks_y);
        DY = [DY,X_y];


        
        % Process Cb channel
        blocks_cb = divide_into_blocks(Cb, k);
        X_cb = form_data_matrix(blocks_cb);
        DCB =[DCB,X_cb];

        
        % Process Cr channel
        blocks_cr = divide_into_blocks(Cr, k);
        X_cr = form_data_matrix(blocks_cr);
        DCR =[DCR,X_cr];

    end
    Ymean=mean(DY,2);
    Cbmean=mean(DCB,2);
    Crmean=mean(DCR,2);



   [U_y, ~, ~] = compute_eigen_space(DY-Ymean*0);
   [U_cb, ~, ~] = compute_eigen_space(DCB-Cbmean*0);
   [U_cr, ~, ~] = compute_eigen_space(DCR-Crmean*0);

    
   U_y = U_y(:,1:nc_y);
   U_cb = U_cb(:,1:nc_ch);
   U_cr = U_cr(:,1:nc_ch);

end

% Function to find eigen coefficients for a test image
function [coeff_y, coeff_cb, coeff_cr] = find_eigen_coefficients(test_image, U_y, U_cb, U_cr, k,Ymean,Cbmean,Crmean)
    test_image_ycbcr = rgb2ycbcr(test_image);
    Y_test = test_image_ycbcr(:,:,1); % Y channel
    Cb_test = test_image_ycbcr(:,:,2); % Cb channel
    Cr_test = test_image_ycbcr(:,:,3); % Cr channel
    
    % Divide test image into blocks
    blocks_y = divide_into_blocks(Y_test, k);
    blocks_cb = divide_into_blocks(Cb_test, k);
    blocks_cr = divide_into_blocks(Cr_test, k);
    % Project onto eigen spaces
    coeff_y = U_y'*(blocks_y-Ymean*0);
    coeff_cb = U_cb'*(blocks_cb-Cbmean*0);
    coeff_cr = U_cr'*(blocks_cr-Crmean*0);
end

% Function to reconstruct the test image from the eigen coefficients
function reconstructed_image = reconstruct_image(coeff_y, coeff_cb, coeff_cr, U_y, U_cb, U_cr, k, image_size)
    [rows, cols, num_channels] = deal(image_size(1),image_size(2),image_size(3));
   
    % If the image is grayscale, set num_channels to 1 for proper handling
    if num_channels == 1
        U_cb = [];  % No need for chroma channels in grayscale
        U_cr = [];
    end
    
    % Reconstruct each channel
    blocks_y_reconstructed = U_y * coeff_y;
    blocks_cb_reconstructed = U_cb * coeff_cb;
    blocks_cr_reconstructed = U_cr * coeff_cr;
    
    % Reshape the blocks back to the image
    reconstructed_y = reshape_blocks_to_image(blocks_y_reconstructed, rows, cols, k);
    
    % Only process Cb and Cr channels if the image is not grayscale
    if num_channels == 3
        reconstructed_cb = reshape_blocks_to_image(blocks_cb_reconstructed, rows, cols, k);
        reconstructed_cr = reshape_blocks_to_image(blocks_cr_reconstructed, rows, cols, k);
        % Combine the channels into the final image
        reconstructed_image = cat(3, reconstructed_y, reconstructed_cb, reconstructed_cr);
        %reconstructed_image = ycbcr2rgb((reconstructed_image)); % Convert back to RGB
    else
        % If it's grayscale, only return the Y channel
        reconstructed_image = reconstructed_y;
    end
end

% Function to reshape blocks back into an image
function img = reshape_blocks_to_image(blocks, rows, cols, k)
    block_idx = 1;
    img = zeros(rows, cols);
    for i = 1:k:rows-k+1
        for j = 1:k:cols-k+1
            block = reshape(blocks(:, block_idx), [k, k]);
            img(i:i+k-1, j:j+k-1) = block;
            block_idx = block_idx + 1;
        end
    end
end

% Main Script Example:
folder_path = 'archive'; % Specify your folder path here
images = read_images_from_folder(folder_path);
ycbcr_images = convert_to_ycbcr(images);

% Process the channels
k = 8; % Block size (e.g., 8x8)
nc_y= 4;
nc_ch=1;

[U_y, U_cb, U_cr,Ymean,Cbmean,Crmean] = process_channels(ycbcr_images, k,nc_y,nc_ch);

% Test with a new image
test_image = imread('ajitrajwade.png'); % Specify the test image path
[height,width,channels] = size(test_image);
        rows_new = floor(height/8) * 8;
        cols_new = floor(width/8) * 8;
        num_pixels = rows_new * cols_new;
        test_image = test_image(1:rows_new, 1:cols_new,:);

[coeff_y, coeff_cb, coeff_cr] = find_eigen_coefficients(test_image, U_y, U_cb, U_cr,k,Ymean,Cbmean,Crmean);

% Reconstruct the image
image_size = size(test_image);  % Get image size
reconstructed_image = reconstruct_image(coeff_y, coeff_cb, coeff_cr, U_y, U_cb, U_cr, k, image_size);


% Display the original and reconstructed images
imshow(test_image);
figure;

ycbcr_image = reconstructed_image;
% % Scale the YCbCr values correctly (if needed)
 ycbcr_image = double(ycbcr_image);    % Convert to double for proper scaling
 ycbcr_image(:,:,1) = (ycbcr_image(:,:,1) - 16) * 255 / (235 - 16); % Scale Y
 ycbcr_image(:,:,2:3) = (ycbcr_image(:,:,2:3) - 16) * 255 / (240 - 16); % Scale Cb and Cr

% % Convert YCbCr back to RGB
 reconstructed_rgb_image = ycbcr2rgb(uint8(ycbcr_image));  % Convert back to RGB

 imshow(reconstructed_rgb_image);  % Reconstructed RGB image

 compression_ratio_y = (size(coeff_y,1)*size(coeff_y,2))/(3*size(test_image,1)*size(test_image,2));
 compression_ratio_ch = 2*(size(coeff_cb,1)*size(coeff_cb,2))/(3*size(test_image,1)*size(test_image,2));

 disp(compression_ratio_y+compression_ratio_ch);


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