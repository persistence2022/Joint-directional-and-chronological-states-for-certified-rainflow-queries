function MAKE_SCALE_MECHANISM_FIGURE
code=fileparts(mfilename('fullpath'));stage=fileparts(code);addpath(code);out=fullfile(stage,'05_figures');data=fullfile(stage,'04_results','scale_mechanism');
S=load(fullfile(data,'scale_mechanism.mat'));T=S.Metrics;P=S.Profiles;C=[0 .447 .698;.835 .369 0];font='Times New Roman';
f=figure('Visible','off','Units','centimeters','Position',[2 2 18 15.5],'Renderer','painters','Color','white');tl=tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
ax=nexttile(tl);hold(ax,'on');
for mi=1:2
 m=[3 5];m=m(mi);y=S.rq(:,mi)/max(S.rq(:,mi));plot(ax,S.query*180/pi,y,'Color',C(mi,:),'LineWidth',1.25,'DisplayName',sprintf('m = %d',m));
 plot(ax,S.theta*180/pi,S.ra(:,mi)/max(S.rq(:,mi)),'o','Color',C(mi,:),'MarkerSize',2.4,'MarkerFaceColor','white','LineWidth',.65,'HandleVisibility','off');
end
xlim(ax,[0 180]);ylim(ax,[0 1.08]);xticks(ax,0:45:180);xlabel(ax,'Projection direction (degrees)');ylabel(ax,'Root / maximum query root');title(ax,'a  Fixed directional shape');legend(ax,'Location','southwest','Box','off','FontSize',8);
drawnow;pos=ax.Position;inset=axes(f,'Position',[pos(1)+.61*pos(3) pos(2)+.10*pos(4) .33*pos(3) .33*pos(4)]);hold(inset,'on');
plot(inset,S.X(:,1),S.X(:,2),'-o','Color',[.25 .25 .25],'LineWidth',.75,'MarkerSize',2.5,'MarkerFaceColor','white');axis(inset,'equal');xlim(inset,[-1.6 2.5]);ylim(inset,[-2.5 3.5]);axis(inset,'off');
text(inset,.15,0,'1,5','FontSize',8);text(inset,2.12,1,'2','FontSize',8);text(inset,-1.52,3,'3','FontSize',8);text(inset,1.15,-2,'4','FontSize',8);title(inset,'Fixed path','FontSize',8,'FontWeight','normal');
ax=nexttile(tl);hold(ax,'on');
for mi=1:2
 m=[3 5];m=m(mi);z=T(T.Exponent==m&T.Method=="Unnormalized geometry",:);plot(ax,z.Log10Scale,100*z.WorstCertificate,'-o','Color',C(mi,:),'LineWidth',1.15,'MarkerSize',2.8,'MarkerIndices',1:2:height(z),'DisplayName',sprintf('Unnormalized, m = %d',m));
 z=T(T.Exponent==m&T.Method=="Normalized geometry",:);plot(ax,z.Log10Scale,100*z.WorstCertificate,'--','Color',C(mi,:),'LineWidth',1.1,'DisplayName',sprintf('Normalized, m = %d',m));
end
yline(ax,5,':','5% gate','Color',[.4 .4 .4],'FontSize',8,'LabelHorizontalAlignment','left','HandleVisibility','off');xlim(ax,[-16 16]);ylim(ax,[0 105]);xticks(ax,-16:8:16);xlabel(ax,'log_{10}(amplitude scale)');ylabel(ax,'Worst query certificate (%)');title(ax,'b  Scale and relative certificate');legend(ax,'Location','northeast','Box','off','FontSize',8);
ax=nexttile(tl);hold(ax,'on');floorval=1e-18;
for mi=1:2
 m=[3 5];m=m(mi);
 for method=1:2
  names=["Unnormalized geometry","Normalized geometry"];z=T(T.Exponent==m&T.Method==names(method),:);y=max(z.CovarianceError,floorval);styles={'-','--'};markers={'o','s'};
  plot(ax,z.Log10Scale,y,'Color',C(mi,:),'LineStyle',styles{method},'Marker',markers{method},'MarkerSize',2.5,'MarkerIndices',1:2:height(z),'LineWidth',.95,'HandleVisibility','off');
  zero=z.CovarianceError==0;plot(ax,z.Log10Scale(zero),y(zero),'v','Color',C(mi,:),'MarkerFaceColor','white','MarkerSize',3,'HandleVisibility','off');
 end
end
set(ax,'YScale','log');xlim(ax,[-16 16]);ylim(ax,[3e-19 1e4]);xticks(ax,-16:8:16);yticks(ax,[1e-18 1e-12 1e-6 1 1e3]);xlabel(ax,'log_{10}(amplitude scale)');ylabel(ax,'Relative scale restoration error');title(ax,'c  Covariance of directional bounds');text(ax,.97,.96,'Zero values: downward triangles','Units','normalized','HorizontalAlignment','right','VerticalAlignment','top','FontSize',8);
ax=nexttile(tl);hold(ax,'on');m=5;normalizer=max(S.rq(:,2));
old=P(P.Exponent==m&P.Method=="Unnormalized geometry",:);new=P(P.Exponent==m&P.Method=="Normalized geometry",:);x=old.Theta*180/pi;
patch(ax,[x;flipud(x)],[old.LowerRestored;flipud(old.UpperRestored)]/normalizer,[.98 .88 .82],'EdgeColor','none','HandleVisibility','off');
patch(ax,[x;flipud(x)],[new.LowerRestored;flipud(new.UpperRestored)]/normalizer,[.68 .84 .93],'EdgeColor','none','DisplayName','Normalized interval');
plot(ax,x,old.UpperRestored/normalizer,'-','Color',C(2,:),'LineWidth',.9,'DisplayName','Unnormalized interval');plot(ax,x,old.LowerRestored/normalizer,'-','Color',C(2,:),'LineWidth',.9,'HandleVisibility','off');
plot(ax,x,new.UpperRestored/normalizer,'-','Color',C(1,:),'LineWidth',.8,'HandleVisibility','off');plot(ax,x,new.LowerRestored/normalizer,'-','Color',C(1,:),'LineWidth',.8,'HandleVisibility','off');
plot(ax,x,old.TruthRoot/normalizer,'k--','LineWidth',1,'DisplayName','Direct rainflow root');xlim(ax,[0 180]);ylim(ax,[0 1.06*max(old.UpperRestored)/normalizer]);xticks(ax,0:45:180);xlabel(ax,'Projection direction (degrees)');ylabel(ax,'Restored root / maximum truth root');title(ax,'d  Restored intervals: scale 10^{-14}, m = 5');leg=legend(ax,'Location','east','Box','off','FontSize',8);drawnow;pp=ax.Position;leg.Position(1:2)=[pp(1)+.38*pp(3),pp(2)+.52*pp(4)];
set(findall(f,'-property','FontName'),'FontName',font);set(findall(f,'Type','axes'),'FontName',font,'FontSize',9,'LineWidth',.65,'TickDir','out','Box','off','Layer','top');set(findall(f,'Type','text'),'FontName',font);set(findall(f,'Type','axes','-not','Tag','legend'),'TitleFontSizeMultiplier',1,'LabelFontSizeMultiplier',1);set(findall(f,'Type','axes'),'TitleFontWeight','normal');
set(f,'PaperUnits','centimeters','PaperSize',[18 15.5],'PaperPosition',[0 0 18 15.5]);drawnow;name='Fig11_Scale_covariance';b=fullfile(out,name);savefig(f,[b '.fig']);print(f,[b '.svg'],'-dsvg','-painters');exportgraphics(f,[b '.pdf'],'ContentType','vector','BackgroundColor','white');exportgraphics(f,[b '.png'],'Resolution',250);close(f);
native=openfig([b '.fig'],'invisible');fonts=unique(string(get(findall(native,'-property','FontName'),'FontName')));audit=struct('NativeReopenVerified',true,'AxesObjects',numel(findall(native,'Type','axes')),'ImageObjects',numel(findall(native,'Type','image')),'TextObjects',numel(findall(native,'Type','text')),'LineObjects',numel(findall(native,'Type','line')),'PatchObjects',numel(findall(native,'Type','patch')),'Fonts',fonts,'WidthMillimetres',180,'HeightMillimetres',155,'Inset','dimensionless five-point path');assert(audit.AxesObjects==5&&audit.ImageObjects==0&&numel(fonts)==1&&fonts=="Times New Roman");close(native);dtstudy.json([b '_native_audit.json'],audit);
writetable(T,[b '_data.csv']);writetable(P,[b '_profiles.csv']);writetable(S.Path,[b '_path.csv']);writetable(S.Roots,[b '_roots.csv']);writetable(S.Anchors,[b '_anchors.csv']);
detailedCaption='Fig. 11. Scale covariance of directional rainflow root bounds. The two geometric implementations use the same path of five points, 32 anchors and 64 queries away from the anchors at 33 amplitude scales from 10^{-16} to 10^{16}. (a) Directional roots for m=3,5, divided by each exponent''s maximum query root. Circles mark anchors and the inset shows the ordered path. (b) Maximum relative minimax cost certificate over 64 queries. Solid and dashed curves denote unnormalized and normalized geometry. An interval with a positive upper bound and zero lower bound has a 100 % certificate. (c) Maximum absolute change in bounds after restoring the scale relative to scale one, divided by the maximum baseline upper root. Downward triangles display exact zeros at 10^{-18}. (d) Restored intervals at scale 10^{-14} and m=5, divided by the maximum direct query root. Direct rainflow counting checks the scaled roots. In (a) to (c), colors identify the exponents. In (d), colors identify implementations.';
caption='Fig. 11. Scale covariance of directional bounds. The same five points, 32 anchors and 64 queries between anchors are evaluated at 33 scales from 10^{-16} to 10^{16}. (a) Roots at m=3,5 relative to each peak query root. Circles denote anchors and the inset gives the point order. (b) Maximum cost certificate over queries. Solid and dashed lines show unnormalized and normalized geometry. The gray line marks 5 %. (c) Maximum absolute change in the restored bounds from unit scale, divided by the peak upper root at unit scale. Downward triangles mark zeros displayed at 10^{-18}. (d) Restored intervals and direct roots at scale 10^{-14} and m=5, divided by the peak direct root. The normalized bounds nearly coincide with the direct counts.';
fid=fopen([b '_caption.txt'],'w','n','UTF-8');fprintf(fid,'%s',caption);fclose(fid);
e=struct('Name',name,'Role','Main','Hypotheses',{{'P2','numerical scale covariance'}},'Source','04_results/scale_mechanism/scale_mechanism.mat','SourceSHA256',dtstudy.hash(fullfile(data,'scale_mechanism.mat')),'Program','02_code/MAKE_SCALE_MECHANISM_FIGURE.m','ProgramSHA256',dtstudy.hash([mfilename('fullpath') '.m']),'Driver','02_code/RUN_SCALE_MECHANISM.m','Native','MATLAB FIG','Vector',{{'SVG','PDF'}},'WidthMillimetres',180,'HeightMillimetres',155,'Font','Times New Roman 8-9 pt','Caption',caption,'DetailedScientificDescription',detailedCaption,'DesignStatus','controlled mechanism illustration with a fixed synthetic input','Status','generated');dtstudy.json([b '_evidence.json'],e);fprintf('Saved %s\n',name);
end
