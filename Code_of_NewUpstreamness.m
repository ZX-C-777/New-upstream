clear
filename = 'ADB MRIO 2009, at constant 2010 prices.xlsx';
row = 2220; 
column = 2525;
t=2009


data = readmatrix(filename, 'Sheet', 1, 'Range', [8, 5, row, column]);

A0=data(1:2205,1:2205) %Intermediate Input
Y0=data(1:2205,2206:2520) %Final demand
X=data(1:2205,2521) %Total output
V01=data(2207,1:2205) %Tax reduction subsidies
V02=data(2211,1:2205) %Value added excluding taxes

check1=sum(A0,1)+V01+V02-X'
check2=sum(A0,2)+sum(Y0,2)-X

Y=sum(Y0,2)
V=V01+V02

%% ------pgdp load------
filename = 'world_pgdp2.xlsx';
row = 1197; 
column = 2;


data2 = readmatrix(filename, 'Sheet', 1, 'Range', [2, 1, row, column]);

t1=(t-2007)*63+1
t2=(t-2007)*63+63
W0=data2(t1:t2,2)

WS0 = repelem(W0, 35);   

WS = repmat(WS0, 1, 63*35); 
WC=WS' 

WY0 = repelem(W0', 5);

%% ------Calculation------
n=2205 %Number of sectors

A=A0./X'

any(isnan(A(:))) 
any(isinf(A(:)))
[row1, col1] = find(isnan(A));
disp([row1, col1]); 
A(isnan(A)) = 0; 


any(X(:) == 0)

L=inv(eye(n)-A)
check3=max(abs(L*Y-X))

A1=A0./X
any(isnan(A1(:))) 
any(isinf(A1(:))) 
A1(isnan(A1)) = 0; 


WSdC=WS./WC 
WCdS=WC./WS 

WYSdC=WS0./WY0 
WYCdS=WY0./WS0 

WSdC(WSdC <= 1) = 0
WCdS(WCdS <= 1) = 0

WYSdC(WYSdC <= 1) = 0
WYCdS(WYCdS <= 1) = 0

YL=sum(Y0.*WYSdC,2)
YH=sum(Y0.*WYCdS,2)


Xd=diag(X)
UL=pinv(Xd)*(YL+(WSdC.*A*L*L+WSdC.*A*L)*Y)
UH=pinv(Xd)*(YH+(WCdS.*A*L*L+WCdS.*A*L)*Y)


res2=[UL,UH] %World
res_chn2=res2(246:280,1:2) %China

res2(:, end+1) = t
res_chn2(:, end+1) = t