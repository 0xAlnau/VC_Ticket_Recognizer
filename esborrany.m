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
for i = 1:1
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
    mr(files, 1) = 1;
    mr(files, columnes) = 1;
    %a les vores també
    mr(1, meitat_columnes) = 1;
    mr(files, meitat_columnes) = 1;
    mr(meitat_files, 1) = 1;
    mr(meitat_files, columnes) = 1;

    grad=imimposemin(grad, mr);

    ws=watershed(grad);
    figure,imshow(ws, []),title('Watershed'), colormap colorcube
end