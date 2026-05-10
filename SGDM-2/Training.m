% Step 1
% Creating a datastore
imds = imageDatastore('Leaf_Disease_Dataset', 'IncludeSubfolders', true, 'LabelSource', 'foldernames');

% Display information about the ImageDatastore
disp(imds);

% Step 2
% Splitting the data
[traindata, testdata] = splitEachLabel(imds, 0.8);

% Step 3
numClasses = numel(categories(imds.Labels));
layers = [
    imageInputLayer([256 256 3])
    convolution2dLayer(5, 32, 'Padding', 'same') % Increased number of filters for better representation
    batchNormalizationLayer
    reluLayer
    maxPooling2dLayer(2, 'Stride', 2)
    fullyConnectedLayer(512)  % Adjusted to a larger size
    reluLayer
    fullyConnectedLayer(numClasses)
    softmaxLayer
    classificationLayer
];
% Step 4
% Training options
options = trainingOptions('sgdm', ...
    'Plots', 'training-progress', ...
    'LearnRateSchedule', 'piecewise', ...
    'MaxEpochs', 30, ...
    'LearnRateDropFactor', 0.2, ...
    'LearnRateDropPeriod', 5, ...
    'MiniBatchSize', 32, ...  % Adjusted for better convergence
    'InitialLearnRate', 0.001);

% Step 5
% Training the network
[net, info] = trainNetwork(traindata, layers, options);

% Save the network
save('leaf_disease_net', 'net');

% Training completed
disp('Training completed');
