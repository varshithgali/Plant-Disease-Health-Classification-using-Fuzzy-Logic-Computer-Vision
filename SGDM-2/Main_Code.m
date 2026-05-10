% Load the neural network model
load leaf_disease_net;

% Get the file from the user
[filename, pathname] = uigetfile('*.*');

% Check if the user pressed cancel
if isequal(filename, 0) || isequal(pathname, 0)
    warndlg('User pressed cancel')
else
    % Read and resize the image
    img = imread(fullfile(pathname, filename));
    img = imresize(img, [256 256]);
    subplot(2,2,1); imshow(img); title("Original Image")
    
    % Classify the image using the neural network
    label = classify(net, img);
    
    % Check if label is defined before using it
    if exist('label', 'var')
        % Read and preprocess the image again
        img = imread(fullfile(pathname, filename));
        img = imresize(img, [256 256]);
        hsvImg = rgb2hsv(img);

        H = hsvImg(:,:,1);
        S = hsvImg(:,:,2);
        V = hsvImg(:,:,3);

        filter = imgaussfilt(H, 2); % Gaussian filter for smoothing
        subplot(2,2,2); imshow(filter); title("Filtered Image")

        % Convert the categorical label to a string
        labelString = char(label);

        % Define categories based on class names
        bacteriaKeywords = {'Black_rot', 'Bacterial_spot', 'Cercospora_leaf_spot', 'Common_rust_', 'Northern_Leaf_Blight'};
        fungiKeywords = {'Apple_scab', 'Powdery_mildew', 'Esca_(Black_Measles)', 'Leaf_blight_(Isariopsis_Leaf_Spot)', 'Powdery_mildew', 'Early_blight', 'Late_blight', 'Leaf_Mold', 'Septoria_leaf_spot'};
        nematodesKeywords = {'Leaf_scorch'};
        virusKeywords = {'Haunglongbing_(Citrus_greening)', 'Tomato_mosaic_virus', 'Tomato_Yellow_Leaf_Curl_Virus', 'Spider_mites Two-spotted_spider_mite'};
        
        if any(contains(labelString, bacteriaKeywords))
            category = 'Bacteria';
        elseif any(contains(labelString, fungiKeywords))
            category = 'Fungi';
        elseif any(contains(labelString, nematodesKeywords))
            category = 'Nematodes';
        elseif any(contains(labelString, virusKeywords))
            category = 'Virus';
        else
            category = 'Normal';
        end

        % Binarization and further processing
        bw = filter > 0.1 & filter < 0.5;
        Bw = ~bw;
        BW2 = bwareafilt(Bw, [5 2000]);

        % Display the binarized image
        subplot(2,2,3); imshow(Bw); title("Binarized Image")
        
        % Display the image with spots
        subplot(2,2,4); imshow(BW2); title("Image with Spots")

        % Count spots in the binary image
        cc = bwconncomp(BW2);
        Spots = cc.NumObjects;

        % Read the fuzzy system
        fisObject = readfis("FuzzyLeaf.fis");

        % Evaluate the fuzzy system
        opt = evalfisOptions('NumSamplePoints', 51);
        evalfisOutput = evalfis(fisObject, Spots, opt);

        % Display the results
        x = ['The disease on the leaf is caused by: ', category];
        y = ['The disease of the leaf is: ', labelString];
        z = ['The leaf is ', num2str(evalfisOutput), '% Healthy'];
        disp(x)
        disp(y)
        disp(z)
    else
        disp('Label not defined. Exiting...')
    end
end
