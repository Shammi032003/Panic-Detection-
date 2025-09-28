clear all
clc
close all
workspace
warning off
delete('PreprocessedFrames\*jpg')
delete('Frames\*jpg')
delete('Background\*jpg')
load Database
addpath('machineLearning/machineLearning/');
[ filename, pathname ] = uigetfile( '*.avi', 'Select an video' );
if isequal(filename,0) || isequal(pathname,0)
    return
end
I=VideoReader(strcat( pathname, filename ));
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
    imwrite(mov(k).cdata,['Frames\',num2str(k),'.jpg']);
end
close(h)
disp('If Play Video give [1]');
CONDI=input(' ');
if isequal(CONDI,1) 
implay([ pathname filename])
input('Hit enter to preprocess the video')
CONDI=[];
end
if isempty(CONDI)
%     for I = 1:nFrames
%     im=imread(['Frames\',num2str(I),'.jpg']);
%     figure(1),subplot(10,10,I),imshow(im);
%     axis off;
%     end
for i = 1:nFrames
    im=imread(['Frames\',num2str(i),'.jpg']);
    G = fspecial('gaussian',[3 3],0.2);
    img1 = imfilter(im,G,'same');
    figure(2),
    imshow(img1);title(['Preprocessed Frame:',num2str(i),'.jpg'])
    imwrite(img1,['PreprocessedFrames\',num2str(i),'.jpg']);
end
end
    inpudir = 'Frames\';
     outdir  = 'bgsubframe\';
     testbs(inpudir,outdir,nFrames);  
for j = 1:nFrames
   bground = imread(['Background\', num2str(j), '.jpg']);
   figure(5),
   imshow(bground);
   title(['Background Subtracted Frame:',num2str(j)],'fontsize',14,'fontname','Times New Roman','color','Black');
   axis off;
end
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
    figure(15),
    subplot(1,2,1),imshow(Y_k)
    hold on
    plot(X(2,:), X(1,:), '.g')
    hold off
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
  subplot(1,2,2), plot(test)
   testfea(k,:)=test(1:150);
end
save testfea testfea
for i=1:nFrames
    I=imread(['Frames\',num2str(i),'.jpg']);
    test=testfea(i,:);
C=gmmclassify(test,train,Group);
    if C==0
        figure(30),imshow(I);title('ABNORMAL')
    else
        figure(30),imshow(I);
    end
end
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