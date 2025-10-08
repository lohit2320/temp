function [ncc_R, ncc_G, ncc_B] = standardNCC(F, H)

    F = double(F);
    H = double(H);

    [h_rows, h_cols, ~] = size(H);
    [F_rows, F_cols, ~] = size(F);

    ncc_R = zeros(F_rows - h_rows + 1, F_cols - h_cols + 1);
    ncc_G = zeros(F_rows - h_rows + 1, F_cols - h_cols + 1);
    ncc_B = zeros(F_rows - h_rows + 1, F_cols - h_cols + 1);

    for c = 1:3
        Hc = H(:,:,c);
        Hc_mean = mean(Hc(:));
        Hc_invariant = Hc - Hc_mean;
        Hc_norm = sqrt(sum(Hc_invariant(:).^2));

        for i = 1:(F_rows - h_rows + 1)
            for j = 1:(F_cols - h_cols + 1)
                Fc_patch = F(i:i+h_rows-1, j:j+h_cols-1, c);
                Fc_mean = mean(Fc_patch(:));
                Fc_prime = Fc_patch - Fc_mean;
                Fc_norm = sqrt(sum(Fc_prime(:).^2));
                ncc_value = sum(sum(Fc_prime .* Hc_invariant)) / (Fc_norm * Hc_norm);


                if c == 1
                    ncc_R(i,j) = (ncc_value+1)/2;
                elseif c == 2
                    ncc_G(i,j) = (ncc_value+1)/2;
                else
                    ncc_B(i,j) = (ncc_value+1)/2;
                end

            end
        end
    end
end
