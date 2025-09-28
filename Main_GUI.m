function varargout = Main_GUI(varargin)
% MAIN_GUI MATLAB code for Main_GUI.fig
%      MAIN_GUI, by itself, creates a new MAIN_GUI or raises the existing
%      singleton*.
%
%      H = MAIN_GUI returns the handle to a new MAIN_GUI or the handle to
%      the existing singleton*.
%
%      MAIN_GUI('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in MAIN_GUI.M with the given input arguments.
%
%      MAIN_GUI('Property','Value',...) creates a new MAIN_GUI or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before Main_GUI_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to Main_GUI_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help Main_GUI

% Last Modified by GUIDE v2.5 02-May-2024 15:47:10

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @Main_GUI_OpeningFcn, ...
                   'gui_OutputFcn',  @Main_GUI_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before Main_GUI is made visible.
function Main_GUI_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to Main_GUI (see VARARGIN)

% Choose default command line output for Main_GUI
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes Main_GUI wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = Main_GUI_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in pushbutton1.
function pushbutton1_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global nFrames

warning off
delete('PreprocessedFrames\*jpg')
delete('Frames\*jpg')
delete('Background\*jpg')
load Database
addpath('machineLearning\*.*');
addpath('machineLearning\machineLearning\');

[ filename, pathname ] = uigetfile( '*.avi', 'Select an video' );

I = VideoReader(strcat( pathname, filename ));
    nFrames = I.numberofFrames;
    vidHeight =  I.Height;
    vidWidth =  I.Width;
    mov(1:nFrames) = ...
    struct('cdata', zeros(vidHeight, vidWidth, 3, 'uint8'),...
           'colormap', []);
       h=waitbar(0,'1','name',['Human Identity and Gender Recognition From Gait'...
'Sequences With Arbitrary Walking Directions']);

for k = 1: nFrames
    waitbar(k/nFrames,h,'Please wait Frame conversing...')
    mov(k).cdata = read( I, k);
    mov(k).cdata = imresize(mov(k).cdata,[256,256]);
    axes(handles.axes1);
    imshow(mov(k).cdata);
    imwrite(mov(k).cdata,['Frames\',num2str(k),'.jpg']);
end

% --- Executes on button press in pushbutton2.
function pushbutton2_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global nFrames

for i = 1:nFrames
    im=imread(['Frames\',num2str(i),'.jpg']);
    G = fspecial('gaussian',[3 3],0.2);
    img1 = imfilter(im,G,'same');
    axes(handles.axes2);
    imshow(img1);title(['Preprocessed Frame:',num2str(i),'.jpg'])
    imwrite(img1,['PreprocessedFrames\',num2str(i),'.jpg']);
    pause(0.01);
end


% --- Executes on button press in pushbutton3.
function pushbutton3_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global nFrames

    inpudir = 'Frames\';
     outdir  = 'bgsubframe\';
     testbs(inpudir,outdir,nFrames);  
for j = 1:nFrames
   bground = imread(['Background\', num2str(j), '.jpg']);
    axes(handles.axes3);
   imshow(bground);
   title(['Background Subtracted Frame:',num2str(j)],...
       'fontsize',10,'fontname','Times New Roman',...
       'color','Black');
   axis off;
   pause(0.01);
end


% --- Executes on button press in pushbutton4.
function pushbutton4_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global nFrames
global testfea

for k = 1:nFrames
    im=imread(['PreprocessedFrames\',num2str(k),'.jpg']);
    im=imresize(im,[256,256]);
    bground = imread(['Background\', num2str(k), '.jpg']);
    [a b]=size(bground);
    for i1=1:a
        for k1=1:b
            if bground(i1,k1)>0
                blob(i1,k1)=im(i1,k1);
            end
        end
    end
end
for k=1:nFrames
    BG= imread(['Background\', num2str(k), '.jpg']);
    Y_k = imread(['Frames\',num2str(k),'.jpg']);
    [r c]=find(BG==255);
    if ~isempty(r) || ~isempty(c)
        F_update = [1 0 1 0; 0 1 0 1; 0 0 1 0; 0 0 0 1];
        Npop_particles = 600;
        Xstd_rgb = 50;
        Xstd_pos = 25;
        Xstd_vec = 5;
        Xrgb_trgt = [255; 0; 0];
        Npix_resolution = [320 262];
        X1 = (max(r)-min(r)).*rand(Npop_particles,1) + min(r);
        X2 = (max(c)-min(c)).*rand(Npop_particles,1) + min(c);
        X3 = zeros(2, Npop_particles);
        X = [X1'; X2'; X3];
        N = size(X, 2);
        X = F_update * X;
        X(1:2,:) = X(1:2,:) + Xstd_pos * randn(2, N);
        X(3:4,:) = X(3:4,:) + Xstd_vec * randn(2, N);
        L = calc(Xstd_rgb, Xrgb_trgt, X(1:2, :), Y_k);
        L = exp(L - max(L));
        Q = L / sum(L, 2);
        R = cumsum(Q, 2);
        N = size(X, 2);
        T = rand(1, N);
        [~, I] = histc(T, R);
        X = X(:, I + 1);
        %     figure(15)
        %    subplot(1,2,1), imshow(Y_k)
        %     title('+++ Showing Particles +++')
        %     hold on
        %     plot(X(3,:), X(1,:), '.g')
        %     hold off
        %     drawnow
    axes(handles.axes4);
%         subplot(1,2,1),
        imshow(Y_k)
        hold on
        plot(X(2,:), X(1,:), '.g')
        hold off
                pause(0.01)

        R=Y_k(round(X(1,:)));
        C=Y_k(round(X(2,:)));
        R=unique(R');
        R=R';
        C=unique(C);
        v=min([length(R) length(C)]);
        Tr=R(1:v);
        Tc=C(1:v);
        HI=imhist(rgb2gray(Y_k));
        test=[Tr Tc HI'];
        
    else
        
        R=imhist(rgb2gray(Y_k));
        test=R';
        
    end
        axes(handles.axes5);

%     figure(15),
    
    plot(test)
    testfea(k,:)=test(1:150);
    
end

save testfea testfea




% --- Executes on button press in pushbutton5.
function pushbutton5_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

global testfea nFrames
load Database

for i=1:nFrames
    pause(0.001)
    I=imread(['Frames\',num2str(i),'.jpg']);
    test=testfea(i,:);
    C=gmmclassify(test,train,Group);
    
    if C==0
        axes(handles.axes6);
        imshow(I);title('ABNORMAL ACTIVITY')
    else
        axes(handles.axes6);
        imshow(I);
    end
    
end


% --- Executes on button press in pushbutton6.
function pushbutton6_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

load Database

class1=gmmclassify(train,train,Group);
[AC,SE,SP,ER]=performance1(Group,class1);
P0=['************ANALYSIS RESULT**********'];   
P00=['************************************'];
P3=['Accuracy of Originality   :',num2str(AC),' % '];
P4=['Sensitivity of Originality   :',num2str(SE)];
P5=['Specificity of Originality  :',num2str(SP)];
P6=['ErrorRate of Originality     :',num2str(ER)];
V=max([length(P0) length(P00) length(P3) length(P4) length(P5) length(P6)]);
sp(1:V)=32;
P0(length(P0)+1:V)=32;
P3(length(P3)+1:V)=32;
P4(length(P4)+1:V)=32;
P5(length(P5)+1:V)=32;
P6(length(P6)+1:V)=32;
P00(length(P00)+1:V)=32;
P01=[P0;sp;P3;sp;P4;sp;P5;sp;P6;sp;P00];
msgbox(P01);
D=[89 AC(1)];
figure,bar(D,0.5)
set(gca,'XTicklabel',{'Existing','Proposed'},'fontsize',15,'fontname','Times New Romen','fontweight','bold')
ylabel('Performance %','fontsize',15,'fontname','Times New Romen','fontweight','bold')
title('Comparsion Chat','fontsize',18,'fontname','Times New Romen','fontweight','bold')



function edit1_Callback(hObject, eventdata, handles)
% hObject    handle to edit1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of edit1 as text
%        str2double(get(hObject,'String')) returns contents of edit1 as a double


% --- Executes during object creation, after setting all properties.
function edit1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end
