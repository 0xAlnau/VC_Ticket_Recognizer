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
for i = 1:length(arxius)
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
    figure,imshow(ws, []),title('Watershed'), colormap colorcube

    %Obtenim boundingbox ticket
    propietats = regionprops('table', ws, 'Area', 'BoundingBox');
    maxima_area = max(propietats.Area(:,1));

    index = find( propietats.Area == maxima_area);
    bbox = propietats.BoundingBox(index, :); %retorna minX, minY, maxX, maxY que engloba tot el tiquet
    min_hor = bbox(:,1);
    min_ver = bbox(:,2);
    max_hor = min( bbox(:,3) + min_hor, columnes);
    max_ver = min( bbox(:,4) + min_ver, files);

    % Esquines
    top_left = [min_hor, min_ver];
    top_right = [max_hor, min_ver];
    bot_left = [min_hor, max_ver];
    bot_right = [max_hor, max_ver];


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
end