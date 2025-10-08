function output = edgeonimage(edge , image)
    edge_mask = edge > 0;
    edgeonimage1 = image;

    channel = edgeonimage1(:,:,1);
    channel(edge_mask) = 0;
    edgeonimage1(:,:,1) = channel;
    channel = edgeonimage1(:,:,2);
    channel(edge_mask) = 0;
    edgeonimage1(:,:,2) = channel;
    channel = edgeonimage1(:,:,3);
    channel(edge_mask) = 0;
    edgeonimage1(:,:,3) = channel;

    output = edgeonimage1;

    
end