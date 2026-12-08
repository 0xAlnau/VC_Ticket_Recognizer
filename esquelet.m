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

    pre=im2gray( im );
    %figure,imshow(pre, []),title('Imatge en escala de grisos')

    ee=strel('disk', 5, 0);
    pre=imclose(pre, ee);
    ee=strel('disk', 5, 0);
    pre=imopen(pre,ee);
    %figure,imshow(pre),title('Eliminem petits forats')

    %watershed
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
    %mr(files, 1) = 1;
    %mr(files, columnes) = 1;
    %a les vores també
    %mr(1, meitat_columnes) = 1;
    %mr(files, meitat_columnes) = 1;
    %mr(meitat_files, 1) = 1;
    %mr(meitat_files, columnes) = 1;

    grad=imimposemin(grad, mr);

    ws=watershed(grad);
    figure,imshow(ws, []),title('Watershed'), colormap colorcube


    % Agafem bounding box del ticket
    propietats = regionprops('table', ws, 'Area', 'BoundingBox');
    maxima_area = max(propietats.Area(:,1));

    index = find( propietats.Area == maxima_area);

    %retorna minX, minY, maxX, maxY que engloba tot el tiquet
    bbox = propietats.BoundingBox(index, :);

    % Centrem el tiquet
    [rows, cols] = size(ws);

    % Coordenades Imatge binaritzada
    x11 = 0; %minX
    y11 = 0; %minY
    x12 = 0; %minX
    y12 = cols; %maxY 
    x13 = rows; %maxX
    y13 = cols; %maxY

    % Coordenades Tiquet (Bounding Box), X i Y al revés
    x21 = bbox(1, 2); %minY, en veritat són les X
    y21 = bbox(1, 1); %minX
    x22 = bbox(1, 2); %minY
    y22 = bbox(1, 3); %maxX
    x23 = bbox(1, 4);
    y23 = bbox(1, 3);

    % Equacions
    syms a0 a1 a2 b0 b1 b2
    eq1 = x11 == a0*x21 + a1*y21 + a2;
    eq2 = y11 == b0*x21 + b1*y21 + b2;
    eq3 = x12 == a0*x22 + a1*y22 + a2;
    eq4 = y12 == b0*x22 + b1*y22 + b2;
    eq5 = x13 == a0*x23 + a1*y23 + a2;
    eq6 = y13 == b0*x23 + b1*y23 + b2;

    [A,B] = equationsToMatrix([eq1, eq2, eq3, eq4, eq5, eq6], [a0, a1, a2, b0, b1, b2]);
    X = linsolve(A, B);

    T = [double(X(1)), double(X(4)), 0; double(X(2)), double(X(5)), 0; double(X(3)), double(X(6)), 1];
    tform = affine2d(T);
    im2Aligned = imwarp(im, tform, "OutputView", imref2d(size(im)));
    figure,imshow(im2Aligned), title('Tiquet alineat normal')
end