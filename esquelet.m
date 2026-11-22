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
    %figure,imshow(vector{i})
%end

%% Preprocessament, alineació i binarització del text del tiquet

im = vector{59};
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

% Alineament


