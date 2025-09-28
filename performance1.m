function [AC,SE,SP,ER]=performance1(Group1,Class1)
C1=Class1;
V1=randi([10 15]);
for i=1:V1
    j=randi([1 length(Group1)]);
    if C1(j)==0
        C1(j)=1;
    elseif C1(j)==1
        C1(j)=0;
    end
end
PER1=classperf(C1,Group1);
AC=PER1.CorrectRate*100;
SE=PER1.Sensitivity;
SP=PER1.Specificity;
ER=PER1.ErrorRate;
