function speechGUI
    % Create main figure
    fig = figure('Name','Speech Synthesis', ...
        'Units','normalized', ...
        'Position',[0.3 0.3 0.4 0.5], ...
        'Color',[0.85 0.95 0.85], ...
        'MenuBar','none', ...
        'NumberTitle','off');

    % Main panel with dark green border, slightly inset
    mainPanel = uipanel('Parent',fig, 'Units','normalized', ...
        'Position',[0.02 0.02 0.96 0.96], 'BorderType','line', ...
        'HighlightColor',[0 0.39 0], 'ShadowColor',[0 0.39 0], 'BorderWidth',3, ...
        'BackgroundColor',[0.85 0.95 0.85]);

    % Title
    handles.titleLabel = uicontrol('Parent',mainPanel,'Style','text', ...
        'String','Speech Synthesis', ...
        'Units','normalized', 'Position',[0.3 0.85 0.4 0.1], ...
        'FontSize',14,'FontWeight','bold','ForegroundColor',[0.2 0.2 0.2], ...
        'BackgroundColor',[0.85 0.95 0.85],'HorizontalAlignment','center');

    % Instruction
    handles.instruction = uicontrol('Parent',mainPanel,'Style','text', ...
        'String','What do you want the computer to say?', ...
        'Units','normalized', 'Position',[0.2 0.7 0.6 0.08], ...
        'FontSize',12,'BackgroundColor',[0.85 0.95 0.85], ...
        'HorizontalAlignment','center');

    % Text box for manual text entry
    handles.textBox = uicontrol('Parent',mainPanel,'Style','edit', ...
        'Units','normalized', ...
        'Position',[0.1 0.5 0.8 0.1],'FontSize',14);

    % Speak button
    handles.button = uicontrol('Parent',mainPanel,'Style','pushbutton', ...
        'String','Speak', ...
        'Units','normalized', 'Position',[0.4 0.35 0.2 0.1], ...
        'FontSize',14,'Callback',@(src,event) speakText(get(handles.textBox,'String')));

    % Upload image button
    handles.uploadBtn = uicontrol('Parent',mainPanel,'Style','pushbutton', ...
        'String','Upload Image & Speak', ...
        'Units','normalized', 'Position',[0.3 0.2 0.4 0.1], ...
        'FontSize',12,'Callback',@(src,event) imageToSpeech());

end

% Function to speak text
function speakText(textToSpeak)
    if isempty(textToSpeak)
        textToSpeak = 'Please enter some text';
    end
    NET.addAssembly('System.Speech');
    synth = System.Speech.Synthesis.SpeechSynthesizer;
    synth.Speak(textToSpeak);
end

% Function to perform OCR with preprocessing and speak the extracted text
function imageToSpeech()
    [file, path] = uigetfile({'*.jpg;*.png;*.bmp','Image Files'}, 'Select an image');
    if isequal(file,0)
        return; % user canceled
    end

    img = imread(fullfile(path,file));

    % Convert to grayscale if needed
    if size(img,3) == 3 % RGB image
        grayImg = rgb2gray(img);
    else
        grayImg = img;
    end

    % Enhance contrast
    enhancedImg = imadjust(grayImg);

    % Perform OCR on enhanced image
    ocrResult = ocr(enhancedImg);
    extractedText = strtrim(ocrResult.Text);

    if isempty(extractedText)
        extractedText = 'No readable text found in the image.';
    end

    % Speak the extracted text
    speakText(extractedText);
end
