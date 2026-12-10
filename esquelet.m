%% Esquelet de la pràctica
%% Carregar arxius

%carpeta = strcat(pwd, '\large-receipt-image-dataset-SRD');
carpeta = strcat(pwd, '\Imatges_inicials');

arxius = dir(fullfile(carpeta,'*.jpg'));
vector = cell(1, length(arxius));
for i = 1:length(arxius)

    ruta = fullfile(carpeta, arxius(i).name);
    vector{i} = imread(ruta);

end

%% Veure els arxius carregats
%for i = 1:length(arxius)
%    figure,imshow(vector{i})
%end

%% Preprocessament
for i = 8:8
    im = vector{i};
    figure,imshow(im),title('Input image')

    % Canvi a gris
    %im = adapthisteq(im2gray(im), 'ClipLimit', 0.02);
    pre = im2gray(im);

    % Filtre open per reflexos de llum
    ee = strel('disk', 5, 0);
    pre = imclose(pre, ee);
    pre = imopen(pre, ee);

    figure,imshow(pre),title('Input image retocada')

    % Binaritzat
    d = 15;
    finestra = ones([d,d]) / 225;
    filter=imfilter(pre, finestra);
    k = 25;
    res = im2uint8(pre > (filter - k));
    figure,imshow(res),title('Imatge binaritzada')

    ee = strel('disk', 10);
    res = imopen(res, ee);
    figure,imshow(res),title('Imatge binaritzada open')

    bb = regionprops(res, 'BoundingBox');

    % Vertexos
    corners=detectHarrisFeatures(res);
    figure,imshow(res),title('Keypoints'), hold on, plot(corners)

    punts=corners.Location;
    %x  y
    minmin= [ min(punts(:,1)) , min(punts(:,2)) ];
    %x  y
    maxmax= [ max(punts(:,1)) , max(punts(:,2)) ];
    
    % x i y estan invertides
    punts_obj = [ minmin(1,2) , minmin(1,1); %top_left
                  minmin(1,2) , maxmax(1,1); %top_right
                  maxmax(1,2) , minmin(1,1)]; %bot_left

    [midax, miday] = size(res);
    punts_esc = [ 1 , 1;
                  1 , miday;
                  midax , 1 ];

    %matriu afí
    [T, inlierIdx] = estimateGeometricTransform2D( double(punts_obj), double(punts_esc), 'affine');
    im2Aligned = imwarp(im, T, "OutputView", imref2d(size(im)));
    figure,imshow(im2Aligned), title('Tiquet alineat normal')

end