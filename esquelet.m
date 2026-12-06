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
im = vector{6};
figure,imshow(im),title('Input image')

% Canvi a gris
im = im2gray(im);

% Filtre open per reflexos de llum
ee = strel('disk', 1);
im = imopen(im, ee);

figure,imshow(im),title('Input image retocada')

%% Watershed (fronteres + binaritzat)
ee = strel('disk', 1);
grad=imsubtract(imdilate(im,ee), imerode(im,ee));
figure, mesh(grad), title('Gradient morfològic')

mr=imextendedmin(grad, 5);
grad2=imimposemin(grad, mr);

segm2=watershed(grad2);
figure,imshow(segm2, []),title('Watershed amb markers Hmin = 5')
colormap colorcube

im_bw_seg = segm2==0;
figure,imshow(segm2==0, []),title('Binaritzat + Watershed')

%% Agafem bounding box del ticket
propietats = regionprops('table', im_bw_seg, 'Area', 'BoundingBox');
maxima_area = max(propietats.Area(:,1))

index = find( propietats.Area == maxima_area)

%retorna minX, minY, maxX, maxY que engloba tot el tiquet
bbox = propietats.BoundingBox(index, :)

%% Centrem el tiquet
[rows, cols] = size(im_bw_seg)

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
im2Aligned = imwarp(im_bw_seg, tform, "OutputView", imref2d(size(im_bw_seg)));
figure,imshow(im2Aligned), title('Tiquet alineat BW')

im2Aligned = imwarp(im, tform, "OutputView", imref2d(size(im)));
figure,imshow(im2Aligned), title('Tiquet alineat normal')