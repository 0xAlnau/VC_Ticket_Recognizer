%% Esquelet de la pràctica
%% Carregar arxius

tmp = matlab.desktop.editor.getActive;
carpeta = cd(fileparts(tmp.Filename));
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
    %figure,imshow(vector{i})
%end

%% Preprocessament, alineació i binarització del text del tiquet

im = vector{1};
figure,imshow(im),title('Input image')

% Canvi a gris
%im = adapthisteq(im2gray(im), 'ClipLimit', 0.02);
im = im2gray(im);

% Filtre open per reflexos de llum
%ee = strel('disk', 1);
%im = imopen(im, ee);

figure,imshow(im),title('Input image retocada')

% Binaritzat
d = 15;
finestra = ones([d,d]) / 225;
filter=imfilter(im, finestra);
k = 25;
res = im2uint8(im > (filter - k));
figure,imshow(res),title('Imatge binaritzada')

ee = strel('disk', 5);
res = imopen(res, ee);
figure,imshow(res),title('Imatge binaritzada open')

bb = regionprops(res, 'BoundingBox');

% Neteja amb close
%ee = strel('disk', 3);
%bin_cl = imclose(res, ee);
%figure,imshow(bin_cl),title('Neteja amb close')

% Vertexos
%corners=detectHarrisFeatures(bin_cl);
%figure,imshow(bin_cl),title('Input Image - Conill'), hold on, plot(corners)

%punts=corners.Location;

%minmin=min(punts);
%[row_min,col_min] = find(punts(:,2)==minmin(:,2));
%minmin=punts(row_min, :)

%maxmax=max(punts);
%[row_max,col_max] = find(punts(:,2)==maxmax(:,2));
%maxmax=punts(row_max, :)