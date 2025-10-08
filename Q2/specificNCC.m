function [ncc_R, ncc_G, ncc_B] = specificNCC(F, H)



ds = 0.2;
F_small = imresize(F, ds, 'bilinear');
H_small = imresize(H, ds, 'bilinear');

F_small = double(F_small);
H_small = double(H_small);

[h_rows, h_cols, ~] = size(H_small);
[F_rows, F_cols, ~] = size(F_small);


white_threshold = 245;
whites_in_image = zeros(h_rows, h_cols);

for i = 1:h_rows
    for j = 1:h_cols
        if H_small(i,j,1) > white_threshold && H_small(i,j,2) > white_threshold && H_small(i,j,3) > white_threshold
            whites_in_image(i,j) = 256;
        end
    end
end


mask = zeros(h_rows, h_cols);
for j = 1:h_cols
    i = 1;
    while i <= h_rows && whites_in_image(i,j) ~= 0
        mask(i,j) = 1; i = i + 1;
    end
end
for j = 1:h_cols
    i = h_rows;
    while i >= 1 && whites_in_image(i,j) ~= 0
        mask(i,j) = 1; i = i - 1;
    end
end
for i = 1:h_rows
    j = 1;
    while j <= h_cols && whites_in_image(i,j) ~= 0
        mask(i,j) = 1; j = j + 1;
    end
end
for i = 1:h_rows
    j = h_cols;
    while j >= 1 && whites_in_image(i,j) ~= 0
        mask(i,j) = 1; j = j - 1;
    end
end

main_template = mask==0;

out_rows = F_rows - h_rows + 1;
out_cols = F_cols - h_cols + 1;
ncc_R = zeros(out_rows, out_cols);
ncc_G = zeros(out_rows, out_cols);
ncc_B = zeros(out_rows, out_cols);


% --- NCC computation ---
for c = 1:3
    Hc = H_small(:,:,c);
    Hc_valid = Hc(main_template);
    Hc_mean = mean(Hc_valid);
    Hc_invariant = Hc_valid - Hc_mean;
    Hc_norm = sqrt(sum(Hc_invariant.^2));

    for i = 1:out_rows
        for j = 1:out_cols
            Fc_patch = F_small(i:i+h_rows-1, j:j+h_cols-1, c);
            Fc_valid = Fc_patch(main_template);
            Fc_mean = mean(Fc_valid);
            Fc_prime = Fc_valid - Fc_mean;
            Fc_norm = sqrt(sum(Fc_prime.^2));

            if Fc_norm == 0 || Hc_norm == 0
                ncc_val = 0;
            else
                ncc_val = sum(Fc_prime .* Hc_invariant) / (Fc_norm * Hc_norm);
            end

            if c == 1
                ncc_R(i,j) = (ncc_val + 1)/2;
            elseif c == 2
                ncc_G(i,j) = (ncc_val + 1)/2;
            else
                ncc_B(i,j) = (ncc_val + 1)/2;
            end
        end
    end
end


ncc_R = imresize(ncc_R, [size(F,1)-size(H,1)+1, size(F,2)-size(H,2)+1], 'bilinear');
ncc_G = imresize(ncc_G, [size(F,1)-size(H,1)+1, size(F,2)-size(H,2)+1], 'bilinear');
ncc_B = imresize(ncc_B, [size(F,1)-size(H,1)+1, size(F,2)-size(H,2)+1], 'bilinear');

ncc_R = min(max(ncc_R,0),1);
ncc_G = min(max(ncc_G,0),1);
ncc_B = min(max(ncc_B,0),1);

end
