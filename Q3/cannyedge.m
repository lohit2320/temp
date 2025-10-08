function final_edges = cannyedge(img, sigma, low_thresh_ratio, high_thresh_ratio)


img = rgb2gray(img);
img = im2double(img);

kernel_size = ceil(sigma * 6);
if mod(kernel_size, 2) == 0
    kernel_size = kernel_size + 1;
end
kernel_radius = floor(kernel_size / 2);
[x, y] = meshgrid(-kernel_radius:kernel_radius, -kernel_radius:kernel_radius);
gaussian_kernel = exp(-(x.^2 + y.^2) / (2 * sigma^2));
gaussian_kernel = gaussian_kernel / sum(gaussian_kernel(:));
smoothed_img = conv2(img, gaussian_kernel, 'same');

sobel_x = [-1 0 1; -2 0 2; -1 0 1];
sobel_y = [-1 -2 -1; 0 0 0; 1 2 1];
Gx = conv2(smoothed_img, sobel_x, 'same');
Gy = conv2(smoothed_img, sobel_y, 'same');

magnitude = sqrt(Gx.^2 + Gy.^2);
suppressed_img = nonMaxSuppression(Gx, Gy, magnitude);

max_val = max(suppressed_img(:));
high_threshold = max_val * high_thresh_ratio;
low_threshold  = high_threshold * low_thresh_ratio;

strong_pixels = suppressed_img > high_threshold;
candidate_pixels = suppressed_img >= low_threshold;

final_edges = imreconstruct(strong_pixels, candidate_pixels);

end

function suppressed_img = nonMaxSuppression(Gx, Gy, magnitude)

    [rows, cols] = size(magnitude);
    suppressed_img = zeros(rows, cols);

    u_x = zeros(rows, cols);
    u_y = zeros(rows, cols);
    nonzero = magnitude > 0;
    u_x(nonzero) = Gx(nonzero) ./ magnitude(nonzero);
    u_y(nonzero) = Gy(nonzero) ./ magnitude(nonzero);

    for i = 2:rows-1
        for j = 2:cols-1
            if magnitude(i,j) == 0
                continue;
            end
            dx = u_x(i,j);
            dy = u_y(i,j);

            i1 = max(1, min(rows, i + round(dy)));
            j1 = max(1, min(cols, j + round(dx)));
            i2 = max(1, min(rows, i - round(dy)));
            j2 = max(1, min(cols, j - round(dx)));

            if magnitude(i,j) >= magnitude(i1,j1) && magnitude(i,j) >= magnitude(i2,j2)
                suppressed_img(i,j) = magnitude(i,j);
            else
                suppressed_img(i,j) = 0;
            end
        end
    end

end
