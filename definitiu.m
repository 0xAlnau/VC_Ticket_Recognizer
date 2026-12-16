%% Esquelet de la pràctica
%% Carregar arxius

carpeta = strcat(pwd, '\large-receipt-image-dataset-SRD');
%carpeta = strcat(pwd, '\Imatges_inicials');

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
for i = 1:10
    im = vector{i};
    figure,imshow(im),title('Input image')

    % Canvi a gris
    pre = im2gray(im);

    % Filtre open per reflexos de llum
    ee = strel('disk', 5, 0);
    pre = imclose(pre, ee);
    ee = strel('disk', 5, 0);
    pre = imopen(pre, ee);
    figure,imshow(pre),title('Input image retocada')

    % Eliminem soroll i millorem contrast
    %pre = imgaussfilt(pre, 1);
    %pre = histeq(pre);
    %figure,imshow(pre),title('Input image preprocessada')

    % Watershed
    [files, columnes] = size(pre);
    ee=strel('disk', 1, 0);
    grad=imsubtract(imdilate(pre,ee), imerode(pre,ee));

    mr=zeros([files, columnes]);
    meitat_files = int32(files/2);
    meitat_columnes = int32(columnes/2);
    mr(meitat_files, meitat_columnes) = 1; %al centre fem 'forat'
    %als vertex també
    mr(1, 1) = 1;
    mr(1, columnes) = 1;
    mr(files, 1) = 1;
    mr(files, columnes) = 1;
    %a les vores també
    %mr(1, meitat_columnes) = 1;
    %mr(files, meitat_columnes) = 1;
    %mr(meitat_files, 1) = 1;
    %mr(meitat_files, columnes) = 1;

    grad=imimposemin(grad, mr);

    ws=watershed(grad);
    %figure,imshow(ws, []),title('Watershed'), colormap colorcube

    %Obtenim boundingbox ticket
    propietats = regionprops('table', ws, 'Area', 'BoundingBox');
    maxima_area = max(propietats.Area(:,1));

    index = find( propietats.Area == maxima_area);
    bbox = propietats.BoundingBox(index, :); %retorna minX, minY, maxX, maxY que engloba tot el tiquet
    min_hor = bbox(:,1);
    min_ver = bbox(:,2);
    max_hor = min( bbox(:,3) + min_hor, columnes);
    max_ver = min( bbox(:,4) + min_ver, files);

    % Vertexos
    contorns = ~(ws==0);

    corners=detectHarrisFeatures( contorns );
    %figure,imshow( ~(ws==0) ),title('Keypoints'), hold on, plot(corners)
    
    punts=corners.Location; %coordenades x (hor), y (ver)
    punts_ind = find( min_hor <= punts(:,1) & punts(:,1) <= max_hor & ...
                      min_ver <= punts(:,2) & punts(:,2) <= max_ver);

    corners=corners( punts_ind, : );
    punts=corners.Location;
    figure,imshow( contorns ),title('Keypoints ticket'), hold on, plot(corners)

    % Partim la imatge en esquerra i dreta, agafem punts de cada banda
    P = punts;
    pivot=mean( P(:,1) );

    meitat1_ind = find( P(:,1) < pivot );
    meitat1 = punts( meitat1_ind, :);
    meitat2_ind = find( P(:,1) >= pivot );
    meitat2 = punts( meitat2_ind, :);

    k = 1;
    for j = 1:1
        lambda1 = mean(meitat1(:,1)); %ens apropa al cantó que volem
        lambda2 = mean(meitat2(:,1));

        meitat1_ind = find( P(:,1) < lambda1 );
        meitat1 = punts( meitat1_ind, :);
        meitat2_ind = find( P(:,1) >= lambda2 );
        meitat2 = punts( meitat2_ind, :);
    end

    min_tl = min(meitat1(:,2));
    top_left = [ mean(meitat1(:,1)) , min_tl];

    max_bl = max(meitat1(:,2));
    bot_left = [ mean(meitat1(:,1)) , max_bl];

    min_tr = min(meitat2(:,2));
    top_right = [ mean(meitat2(:,1)) , min_tr];

    max_br = max(meitat2(:,2));
    bot_right = [mean(meitat2(:,1)) , max_br];

    bot_left = [ bot_left(1,1), bot_right(1,2) ]; %creem rectes entre punts
    top_right= [ bot_right(1,1), top_right(1,2)];

    % Transformació Afí 1
    punts_obj = [ bot_left;
                  top_right; 
                  bot_right];

    punts_esc = [ [1        , files];
                  [columnes , 1];
                  [columnes , files] ];

    %matriu afí 1
    [T, inlierIdx] = estimateGeometricTransform2D( double(punts_obj), double(punts_esc), 'affine');
    im2Aligned1 = imwarp(im, T, "OutputView", imref2d(size(pre)));
    figure,imshow(im2Aligned1), title('Tiquet alineat normal 1')


    % Transformació Afí 2
    %top_left_hom = [top_left(1,1); top_left(1,2); 1];
    %top_left2 = T.T * top_left_hom;
    %top_left2 = [top_left2(1,1), top_left2(2,1)];

    %punts_obj = [ top_left2; %top_left
    %              1, files; %bot_left
    %              columnes, files ]; %bot_right

    %punts_esc = [ 1 , 1;
    %              1 , files;
    %              columnes , files ];

    %matriu afí 1
    %[T, inlierIdx] = estimateGeometricTransform2D( double(punts_obj), double(punts_esc), 'affine');
    %im2Aligned2 = imwarp(im2Aligned1, T, "OutputView", imref2d(size(pre)));
    %figure,imshow(im2Aligned2), title('Tiquet alineat normal 2')

    

    

end