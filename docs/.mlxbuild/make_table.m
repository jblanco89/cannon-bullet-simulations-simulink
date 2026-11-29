function make_table(file, headers, rows, colw, align, fs)
%MAKE_TABLE Render a clean table to a PNG for embedding in a Live Script.
%   colw   : relative column widths (sum ~ 1)
%   align  : cellstr of 'l' | 'c' | 'r' per column
%   fs     : font size in points

nC = numel(headers);
nR = size(rows,1);
colw = colw(:)'/sum(colw);

figW = 7.4;
rowH = 0.30;                       % inches per body row
hdrH = 0.34;
figH = hdrH + rowH*nR + 0.03;
f = figure('Color','w','Units','inches','Position',[1 1 figW figH]);
ax = axes(f,'Position',[0 0 1 1]); hold(ax,'on');
axis(ax,'off'); xlim(ax,[0 1]); ylim(ax,[0 figH]);

hdrCol = [0.184 0.310 0.435];      % #2F4F6F
altCol = [0.949 0.965 0.984];
lineCol = [0.72 0.76 0.82];

yTop = figH;
yHdrBot = figH - hdrH;

% header band
patch(ax,[0 1 1 0],[yHdrBot yHdrBot yTop yTop],hdrCol,'EdgeColor','none');

% body bands
for i = 1:nR
    yb = yHdrBot - rowH*i;
    if mod(i,2)==0
        patch(ax,[0 1 1 0],[yb yb yb+rowH yb+rowH],altCol,'EdgeColor','none');
    end
end

% grid
plot(ax,[0 1],[yHdrBot yHdrBot],'-','Color',hdrCol,'LineWidth',1.1);
plot(ax,[0 1],[0 0],'-','Color',lineCol,'LineWidth',1.0);
xEdge = [0 cumsum(colw)];
for k = 2:nC
    plot(ax,[xEdge(k) xEdge(k)],[0 figH],'-','Color',lineCol,'LineWidth',0.6);
end

% text
padX = 0.008;
for k = 1:nC
    x0 = xEdge(k); x1 = xEdge(k+1);
    switch align{k}
        case 'l', x = x0 + padX; ha = 'left';
        case 'r', x = x1 - padX; ha = 'right';
        otherwise, x = (x0+x1)/2; ha = 'center';
    end
    text(ax,x,figH-hdrH/2,headers{k},'HorizontalAlignment',ha, ...
        'VerticalAlignment','middle','FontSize',fs,'FontWeight','bold', ...
        'Color',[1 1 1],'Interpreter','none');
    for i = 1:nR
        yc = yHdrBot - rowH*i + rowH/2;
        text(ax,x,yc,rows{i,k},'HorizontalAlignment',ha, ...
            'VerticalAlignment','middle','FontSize',fs, ...
            'Color',[0.10 0.12 0.16],'Interpreter','none');
    end
end

exportgraphics(f,file,'Resolution',200);
close(f);
end
