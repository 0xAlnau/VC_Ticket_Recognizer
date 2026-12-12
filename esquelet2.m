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
%1:length(vector)
for i = 5:5
    im = vector{i};
    %figure,imshow(im),title('Input image')

    % Canvi a gris
    %im = adapthisteq(im2gray(im), 'ClipLimit', 0.02);
    pre = im2gray(im);

    % Filtre close per treure lletra
    ee = strel('disk', 5, 0);
    pre = imclose(pre, ee);

    figure,imshow(pre),title('Input image neta')

    % Binaritzat
    d = 15;
    finestra = ones([d,d]) / 225;
    filter=imfilter(pre, finestra);
    k = 25;
    bin = im2uint8(pre > (filter - k));
    figure,imshow(bin),title('Imatge binària')

    % Tancament de forats
    %marker = bin;
    %marker(2:end-1, 2:end-1) = 0;
    %rec=imreconstruct(marker, bin);
    ee = strel('disk', 30);
    rec = imopen(bin, ee);
    figure,imshow(rec),title("Imatge binària sense forats")

    % Labelling
    eti = bwlabel(rec, 4);
    figure,imshow(eti, []),title('Etiquetat')
    colormap colorcube

    dades=regionprops(eti, 'all');
    arees=[dades.Area];
    [~, idx] = max(arees);
    obj = eti == idx;
    figure,imshow(obj, []), title('Etiqueta amb més àrea')
    
    % Corners (Harris)
    corners=detectHarrisFeatures(obj);
    figure,imshow(obj),title('Corners'), hold on, plot(corners)

    punts=corners.Location;
    
    % Trobar cantonades ticket
    suma = punts(:,1) + punts(:,2);
    resta = punts(:,1) - punts(:,2);

    [~, idx_min] = min(suma);
    [~, idx_max] = max(suma);
    [~, idx_max_resta] = max(resta);
    [~, idx_min_resta] = min(resta);

    punt_sup_izq = punts(idx_min,:);
    punt_inf_der = punts(idx_max,:);
    punt_sup_der = punts(idx_max_resta,:);
    punt_inf_izq = punts(idx_min_resta,:);

    punts_obj = [punt_sup_izq; punt_inf_izq; punt_sup_der];
    
    figure, imshow(obj), title('Punts objecte'), hold on
    plot(punts_obj(:,1), punts_obj(:,2), 'r+', 'MarkerSize', 10)

    % Transformació (try catch perquè algunes imatges donen error)

    [midax, miday] = size(obj);
    punts_esc = [ 1 , 1; 1 , midax; miday , 1 ];
    
    try
        [T, inlierIdx] = estimateGeometricTransform2D( double(punts_obj), double(punts_esc), 'affine');
        im2Aligned = imwarp(im, T, "OutputView", imref2d(size(im)));
        figure,imshow(im2Aligned), title('Tiquet alineat normal')

        d = 15;
        finestra = ones([d,d]) / 225;
        filter=imfilter(im2Aligned, finestra);
        k = 25;
        bin = im2uint8(im2Aligned > (filter - k));
        figure,imshow(bin),title('Imatge binària')


    catch ME
        warning('Error a la imatge %d: %s', i, ME.message)
        continue
    end
end