function output = unsharpmasking(image, sigma, scale)

    img = double(image);
    radius = ceil(3 * sigma);
    kernel_size = 2 * radius + 1;
    h = fspecial('gaussian', [kernel_size kernel_size], sigma);
    output = zeros(size(img));
    
    for c = 1:3
        unsharpened = imfilter(img(:,:,c), h, 'replicate');
        unsharp_mask = img(:,:,c) - unsharpened;
        temp = img(:,:,c) + scale * unsharp_mask;
        min_val = min(img(:,:,c), [], 'all');
        max_val = max(img(:,:,c), [], 'all');
        output(:,:,c) = max(min(temp, max_val), min_val);
    end
end
