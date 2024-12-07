% Main function to process all images in a folder
function process_images(folder_path, block_size, k_components)
    % Get all *.png files from the folder
    image_files = dir(fullfile(folder_path, '*.png'));
    
    % Initialize matrices to store all blocks for each channel (Y, Cb, Cr)
    blocks_Y = [];
    blocks_Cb = [];
    blocks_Cr = [];
    
    % Process each image
    for i = 1:length(image_files)
        % Read the current image
        img = imread(fullfile(folder_path, image_files(i).name));
        
        % Convert the image to YCbCr format
        img_YCbCr = rgb2ycbcr(img);
        
        % Extract the Y, Cb, Cr channels
        Y = img_YCbCr(:,:,1);
        Cb = img_YCbCr(:,:,2);
        Cr = img_YCbCr(:,:,3);
        
        % Divide each channel into blocks and flatten them
        blocks_Y = [blocks_Y, divide_into_blocks(Y, block_size)];
        blocks_Cb = [blocks_Cb, divide_into_blocks(Cb, block_size)];
        blocks_Cr = [blocks_Cr, divide_into_blocks(Cr, block_size)];
    end
    
    % Perform SVD for each channel to form the eigen space
    [U_Y, S_Y, V_Y] = svd(blocks_Y, 'econ');
    [U_Cb, S_Cb, V_Cb] = svd(blocks_Cb, 'econ');
    [U_Cr, S_Cr, V_Cr] = svd(blocks_Cr, 'econ');
    
    % Select the top k_components eigenvectors (only first k_components)
    U_Y = U_Y(:, 1:k_components);
    U_Cb = U_Cb(:, 1:k_components);
    U_Cr = U_Cr(:, 1:k_components);
    
    % Example: Load a test image and find the eigen coefficients
    test_image = imread('kodim07.png'); % Replace with your test image
    test_img_YCbCr = rgb2ycbcr(test_image);
    
    % Find the eigen coefficients for the test image
    eigen_coeffs_Y = find_eigen_coeffs(test_img_YCbCr(:,:,1), U_Y, block_size);
    eigen_coeffs_Cb = find_eigen_coeffs(test_img_YCbCr(:,:,2), U_Cb, block_size);
    eigen_coeffs_Cr = find_eigen_coeffs(test_img_YCbCr(:,:,3), U_Cr, block_size);
    
    % Reconstruct the image from the eigen coefficients
    reconstructed_Y = reconstruct_image(eigen_coeffs_Y, U_Y, size(test_img_YCbCr(:,:,1)), block_size);
    reconstructed_Cb = reconstruct_image(eigen_coeffs_Cb, U_Cb, size(test_img_YCbCr(:,:,2)), block_size);
    reconstructed_Cr = reconstruct_image(eigen_coeffs_Cr, U_Cr, size(test_img_YCbCr(:,:,3)), block_size);
    
    % Combine the channels back to the YCbCr format
    reconstructed_img = cat(3, reconstructed_Y, reconstructed_Cb, reconstructed_Cr);
    reconstructed_img_rgb = ycbcr2rgb(uint8(reconstructed_img));  % Convert back to RGB
    
    % Display the original and reconstructed images
    figure;
    subplot(1, 2, 1);
    imshow(test_image);
    title('Original Image');
    
    subplot(1, 2, 2);
    imshow(reconstructed_img_rgb);
    title('Reconstructed Image');
    
    % Optionally, compute the error
    compute_error(test_image, reconstructed_img_rgb);
end

% Function to divide an image channel into blocks of size kxk
function blocks = divide_into_blocks(channel, block_size)
    [m, n] = size(channel);
    num_blocks_vertical = floor(m / block_size);
    num_blocks_horizontal = floor(n / block_size);
    
    blocks = zeros(block_size^2, num_blocks_vertical * num_blocks_horizontal);
    block_idx = 1;
    
    for i = 1:num_blocks_vertical
        for j = 1:num_blocks_horizontal
            % Extract each block and flatten it into a vector
            block = channel((i-1)*block_size+1:i*block_size, (j-1)*block_size+1:j*block_size);
            blocks(:, block_idx) = block(:);  % Flatten the block and store it
            block_idx = block_idx + 1;
        end
    end
end

% Subroutine to find eigen coefficients for a test image channel
function eigen_coeffs = find_eigen_coeffs(test_channel, U, block_size)
    blocks_test = divide_into_blocks(test_channel, block_size);  % Divide test image into blocks
    eigen_coeffs = U' * blocks_test;  % Project the test image blocks onto the eigen space
end

% Subroutine to reconstruct the image from eigen coefficients
function reconstructed_channel = reconstruct_image(eigen_coeffs, U, img_size, block_size)
    % Reconstruct the blocks from the eigen coefficients
    reconstructed_blocks = U * eigen_coeffs;
    
    % Reshape the blocks back into the image
    num_blocks_vertical = img_size(1) / block_size;
    num_blocks_horizontal = img_size(2) / block_size;
    
    reconstructed_channel = zeros(img_size);
    block_idx = 1;
    
    for i = 1:num_blocks_vertical
        for j = 1:num_blocks_horizontal
            % Reshape the block back to the original block size
            block = reshape(reconstructed_blocks(:, block_idx), block_size, block_size);
            reconstructed_channel((i-1)*block_size+1:i*block_size, (j-1)*block_size+1:j*block_size) = block;
            block_idx = block_idx + 1;
        end
    end
end

% Function to compute the error between the original and reconstructed image
function compute_error(original_img, reconstructed_img)
    error = immse(original_img, reconstructed_img);
    fprintf('Mean Squared Error (MSE) between original and reconstructed image: %f\n', error);
end
