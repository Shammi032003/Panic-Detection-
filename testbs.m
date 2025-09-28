function testbs(inpudir,outdir,nFrames)
cho=waitbar(0,'1','name','Background subtraction');
for i = 1:nFrames
    waitbar(i/nFrames,cho,'Please wait...');
     img=imread([inpudir, num2str(i), '.jpg']);
fr = img;
fr=imresize(fr,[256 256]);
bg_bw = imread('Frames\1.jpg');
bg_bw=imresize(bg_bw,[256 256]);
bg_bw = rgb2gray(bg_bw);
fr_bw = rgb2gray(fr); 

[height, width] =size(fr_bw);
fr_diff = abs(double(fr_bw) - double(bg_bw));
size(fr_diff);
for j=1:width
for k=1:height

if ((fr_diff(k,j) > 54))
fg(k,j) = fr_bw(k,j);
else
fg(k,j) = 0;
end

if (fr_bw(k,j) > bg_bw(k,j))
bg_bw(k,j) = bg_bw(k,j) + 1;
elseif (fr_bw(k,j) < bg_bw(k,j))
    bg_bw(k,j) = bg_bw(k,j) - 1;
end

end
end

[r c] = size(fg);
bwimm = fg;

    for l = 1:r
        for k = 1:c
            if fg(l,k) > 0 
             bwimm(l,k) = 255;   
            end
        end
    end
    se=strel('disk',5);
    bwimm=imclose(bwimm,se);
    bw=bwareaopen(bwimm,300);
   imwrite(bw,['Background\', num2str(i), '.jpg']);
end
close(cho)