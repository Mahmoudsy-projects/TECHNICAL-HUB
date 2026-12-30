// Research build based on Mahmoud Seyedi MT4 indicators.
input int                RSI1_Period      = 5;                 // RSI 1 period (fast, light)
input int                RSI2_Period      = 14;                // RSI 2 period (slow, dark)
input ENUM_APPLIED_PRICE RSI1_Price       = PRICE_CLOSE;       // RSI 1 applied price
input ENUM_APPLIED_PRICE RSI2_Price       = PRICE_CLOSE;       // RSI 2 applied price
input int                RSI1_Width       = 2;                 // RSI 1 line width
input int                RSI2_Width       = 3;                 // RSI 2 line width
input double             Level_Upper      = 70.0;              // Overbought level
input double             Level_Lower      = 30.0;              // Oversold level
input double             Level_Upper2     = 80.0;              // Extreme overbought level
input double             Level_Lower2     = 20.0;              // Extreme oversold level
input bool               AutoContrast     = true;              // Auto colors based on chart background
input color              RSI1_ManualColor = C'200,200,200';    // RSI 1 color (when AutoContrast = false)
input color              RSI2_ManualColor = C'70,70,70';       // RSI 2 color (when AutoContrast = false)
input bool               ShowShade        = true;              // Show shaded zone
input color              ShadeColor       = C'170,115,135';    // Shade color (dusty pink)
input int                ShadeWidth       = 4;                 // Shade bar width (increase when zoomed in)
input int   FastEMA      = 12;
input int   SlowEMA      = 26;
input int   SignalPeriod = 9;
input color MACDColor   = clrDodgerBlue; // used for both current (histogram) and reference (line) MACD
input color SignalColor = clrRed;        // used for both current and reference signal lines
input int   TenkanPeriod        = 9;
input int   KijunPeriod         = 26;
input int   SenkouSpanBPeriod   = 52;
input bool  ShowTenkan          = true;
input bool  ShowKijun           = true;
input bool  ShowCloud           = true;
input bool  ShowChikou          = false; // often not needed day-to-day - default off
input bool  ShowHtfTenkan       = true;
input bool  ShowHtfKijun        = true;
input ENUM_TIMEFRAMES HigherTimeframe = PERIOD_H1; // intended options: M30 / H1 / H4 / D1
input bool  StartVisible        = false; // Initial state when attached: on/off
input color Btn_Active_Color    = C'44,85,165';
input color Btn_Inactive_Color  = C'242,242,242';
#property strict
#property version "1.02"
#property indicator_separate_window
#property indicator_buffers 4
#include <Canvas/Canvas.mqh>
enum View { Closed=0, DualRSI=1, MTF_MACD=2 };
input View StartView=Closed;
input int OpenHeight=130;
#define PREFIX "DrawPanel_Btn_Tech10_"
#define LAYER "Tech10_Ichimoku"
View techView;
int savedHeight,filled=0;
bool ichiVisible,dirty=true;
bool techExpanded=false;
uint techTouch=0;
CCanvas layer;
int cw=0,ch=0;
double ShadeHi[],ShadeLo[],BufRSI2[],BufRSI1[];
color g_lastBg=clrNONE,gGrayBase,gCloudColor;
ENUM_TIMEFRAMES gRefTF;
int gRefFast,gRefSlow,gRefSignal;
string Key(string suffix){return "TechLab10_"+(string)ChartID()+"_"+suffix;}
void ClearBuffers(){
 ArrayInitialize(ShadeHi,EMPTY_VALUE); ArrayInitialize(ShadeLo,EMPTY_VALUE);
 ArrayInitialize(BufRSI2,EMPTY_VALUE); ArrayInitialize(BufRSI1,EMPTY_VALUE);
 filled=0;
}
void Configure(){
 ClearBuffers();
 IndicatorSetInteger(INDICATOR_HEIGHT,techView==Closed?8:savedHeight);
 IndicatorSetInteger(INDICATOR_LEVELS,techView==DualRSI?4:0);
 string names[4]={"MACD","Signal","Reference","Ref signal"};
 for(int k=0;k<4;k++){
    SetIndexEmptyValue(k,EMPTY_VALUE); SetIndexDrawBegin(k,0);
    SetIndexLabel(k,NULL); SetIndexStyle(k,DRAW_NONE);
    if(techView==MTF_MACD) SetIndexLabel(k,names[k]);
 }
 if(techView==DualRSI){
    SetIndexLabel(2,"RSI "+(string)RSI2_Period); SetIndexLabel(3,"RSI "+(string)RSI1_Period);
    SetIndexDrawBegin(2,RSI2_Period);SetIndexDrawBegin(3,RSI1_Period);
    SetLevelValue(0,Level_Lower2);SetLevelValue(1,Level_Lower);
    SetLevelValue(2,Level_Upper);SetLevelValue(3,Level_Upper2);
    IndicatorDigits(2);ApplyStyle();
 }else if(techView==MTF_MACD){
    IndicatorDigits(Digits+1);
    MACDStyles();
 }
 IndicatorShortName(techView==Closed?" ":techView==DualRSI?"Dual RSI":"MACD ~"+TimeframeLabel(gRefTF));
}
void Refill(int count,int previous){
 if(count<1 || techView==Closed)return;
 if(previous>count || previous<=0){ClearBuffers();previous=0;}
 filled=techView==DualRSI?CalcRSI(count,previous):CalcMACD(count,previous);
}
int OnInit(){
 if(OpenHeight<30 || TenkanPeriod<1 || KijunPeriod<1 || SenkouSpanBPeriod<1 ||
    RSI1_Period<2 || RSI2_Period<2 || FastEMA<1 || SlowEMA<=FastEMA || SignalPeriod<1)return INIT_PARAMETERS_INCORRECT;
 SetIndexBuffer(0,ShadeHi);SetIndexBuffer(1,ShadeLo);SetIndexBuffer(2,BufRSI2);SetIndexBuffer(3,BufRSI1);
 ArraySetAsSeries(ShadeHi,true);ArraySetAsSeries(ShadeLo,true);ArraySetAsSeries(BufRSI2,true);ArraySetAsSeries(BufRSI1,true);
 techView=StartView;ichiVisible=StartVisible;
 if(GlobalVariableCheck(Key("techView")))techView=(View)(int)GlobalVariableGet(Key("techView"));
 if(GlobalVariableCheck(Key("ichi")))ichiVisible=GlobalVariableGet(Key("ichi"))>0;
 savedHeight=OpenHeight;
 SetupMACD();Configure();Layout();
 if(!EventSetMillisecondTimer(80))EventSetTimer(1);
 return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){
 EventKillTimer();layer.Destroy();
 for(int j=0;j<4;j++)ObjectDelete(0,PREFIX+(string)j);
 if(reason==REASON_REMOVE){GlobalVariableDel(Key("techView"));GlobalVariableDel(Key("ichi"));}
}
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
 const double &open[],const double &high[],const double &low[],const double &close[],
 const long &tick_volume[],const long &volume[],const int &spread[]){
 Refill(rates_total,prev_calculated==0?0:filled);
 if(ichiVisible)dirty=true;
 return rates_total;
}
void OnChartEvent(const int id,const long &lp,const double &dp,const string &sp){
 if(id==CHARTEVENT_CHART_CHANGE){dirty=true;return;}
 if(id!=CHARTEVENT_OBJECT_CLICK)return;
 if(sp==PREFIX+"3"){
    ObjectSetInteger(0,sp,OBJPROP_STATE,false);
    techTouch=GetTickCount();
    techExpanded=!techExpanded;
    Layout();
    return;
 }
 if(!techExpanded)return;
 for(int j=0;j<3;j++)if(sp==PREFIX+(string)j){
   techTouch=GetTickCount();
   ObjectSetInteger(0,sp,OBJPROP_STATE,false);
   if(j==0){
      ichiVisible=!ichiVisible;GlobalVariableSet(Key("ichi"),ichiVisible?1:0);
      if(!ichiVisible){layer.Destroy();cw=0;ch=0;}
   }else{
      int pane=ChartWindowFind();
      if(techView!=Closed && pane>0){
        int h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,pane);
        if(h>=30)savedHeight=h;
      }
      techView=techView==(View)j?Closed:(View)j;
      GlobalVariableSet(Key("techView"),(double)techView);
      Configure();Refill(MathMin(Bars,ArraySize(ShadeHi)),0);
   }
   dirty=true;Layout();ChartRedraw();return;
 }
}
void OnTimer(){
 if(techExpanded && GetTickCount()-techTouch>=60000) techExpanded=false;
 Layout();
 if(ichiVisible && dirty){dirty=false;PaintCloud();}
}
double Luminance(const color c)
{
   int r = (int)(c & 0xFF);
   int g = (int)((c >> 8) & 0xFF);
   int b = (int)((c >> 16) & 0xFF);
   return(0.299 * r + 0.587 * g + 0.114 * b);
}

//+------------------------------------------------------------------+
color ShiftColor(const color c, const int delta)
{
   int r = (int)(c & 0xFF)         + delta;
   int g = (int)((c >> 8) & 0xFF)  + delta;
   int b = (int)((c >> 16) & 0xFF) + delta;
   r = MathMax(0, MathMin(255, r));
   g = MathMax(0, MathMin(255, g));
   b = MathMax(0, MathMin(255, b));
   return((color)(r | (g << 8) | (b << 16)));
}

//+------------------------------------------------------------------+
void ApplyStyle()
{
   color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   g_lastBg = bg;

   color c1, c2, lv;
   if(AutoContrast)
   {
      double L = Luminance(bg);
      if(L < 100.0)            // dark background
      {
         c1 = C'245,245,245';  // fast: near white
         c2 = C'150,150,150';  // slow: medium gray
      }
      else if(L < 160.0)       // mid-gray background
      {
         c1 = C'255,255,255';  // fast: white
         c2 = C'25,25,25';     // slow: near black
      }
      else                     // light background
      {
         c1 = C'120,120,120';  // fast: gray (still clearly visible)
         c2 = C'25,25,25';     // slow: near black
      }
      lv = ShiftColor(bg, (L < 128.0) ? 45 : -45);
   }
   else
   {
      c1 = RSI1_ManualColor;
      c2 = RSI2_ManualColor;
      lv = clrSilver;
   }

   int shadeType = ShowShade ? DRAW_HISTOGRAM : DRAW_NONE;
   SetIndexStyle(0, shadeType, STYLE_SOLID, ShadeWidth, ShadeColor);
   SetIndexStyle(1, shadeType, STYLE_SOLID, ShadeWidth, bg);
   SetIndexStyle(2, DRAW_LINE, STYLE_SOLID, RSI2_Width, c2);
   SetIndexStyle(3, DRAW_LINE, STYLE_SOLID, RSI1_Width, c1);
   SetLevelStyle(STYLE_DOT, 1, lv);
}

//+------------------------------------------------------------------+
void ComputeGrayShades()
{
   long bg = ChartGetInteger(0, CHART_COLOR_BACKGROUND, 0);
   int r = (int)(bg & 0xFF);
   int g = (int)((bg >> 8) & 0xFF);
   int b = (int)((bg >> 16) & 0xFF);
   double luminance = 0.299 * r + 0.587 * g + 0.114 * b;

   if(luminance < 128)
   {
      // dark background -> use light grays
      gGrayBase    = clrSilver;
   }
   else
   {
      // light background -> use dark grays
      gGrayBase    = clrDimGray;
   }
   // Cloud: one fixed, background-independent gray. (Bull/bear tinting was
   // dropped for now while diagnosing why the fill wasn't rendering at all -
   // simplify first, get a working fill, then revisit differentiation.)
   gCloudColor = clrGray;
}

//+------------------------------------------------------------------+
//| Persistence + toggle button (same pattern as every other tool)    |
//+------------------------------------------------------------------+
void MACDStyles(){
SetIndexStyle(0, DRAW_HISTOGRAM, STYLE_SOLID, 2, MACDColor);
   SetIndexStyle(1, DRAW_LINE,      STYLE_SOLID, 1, SignalColor);
   SetIndexStyle(2, DRAW_LINE,      STYLE_SOLID, 3, MACDColor);
   SetIndexStyle(3, DRAW_LINE,      STYLE_SOLID, 3, SignalColor);

   }
void SetupMACD(){
gRefTF = GetReferenceTimeframe((ENUM_TIMEFRAMES)Period());
   int ratio  = GetPeriodMultiplier((ENUM_TIMEFRAMES)Period());
   gRefFast   = FastEMA      * ratio;
   gRefSlow   = SlowEMA      * ratio;
   gRefSignal = SignalPeriod * ratio;

   }
ENUM_TIMEFRAMES GetReferenceTimeframe(ENUM_TIMEFRAMES tf)
{
   switch(tf)
   {
      case PERIOD_M1:  return(PERIOD_M15);
      case PERIOD_M5:  return(PERIOD_H1);
      case PERIOD_M15: return(PERIOD_H4);
      case PERIOD_M30: return(PERIOD_D1);
      case PERIOD_H1:  return(PERIOD_D1);
      case PERIOD_H4:  return(PERIOD_W1);
      case PERIOD_D1:  return(PERIOD_MN1);
      case PERIOD_W1:  return(PERIOD_MN1);
      case PERIOD_MN1: return(PERIOD_MN1);
      default:         return(PERIOD_H4);
   }
}

//+------------------------------------------------------------------+
//| Ratio used to scale FastEMA/SlowEMA/SignalPeriod so the reference  |
//| MACD is computed directly on the current timeframe's bars (smooth, |
//| no staircase) while still approximating the mapped higher TF.      |
//+------------------------------------------------------------------+
int GetPeriodMultiplier(ENUM_TIMEFRAMES tf)
{
   switch(tf)
   {
      case PERIOD_M1:  return(15);
      case PERIOD_M5:  return(12);
      case PERIOD_M15: return(16);
      case PERIOD_M30: return(48);
      case PERIOD_H1:  return(24);
      case PERIOD_H4:  return(42);
      case PERIOD_D1:  return(30);
      case PERIOD_W1:  return(4);
      case PERIOD_MN1: return(1);
      default:         return(4);
   }
}

string TimeframeLabel(ENUM_TIMEFRAMES tf)
{
   switch(tf)
   {
      case PERIOD_M1:  return("M1");
      case PERIOD_M5:  return("M5");
      case PERIOD_M15: return("M15");
      case PERIOD_M30: return("M30");
      case PERIOD_H1:  return("H1");
      case PERIOD_H4:  return("H4");
      case PERIOD_D1:  return("D1");
      case PERIOD_W1:  return("W1");
      case PERIOD_MN1: return("MN1");
      default:         return("TF");
   }
}

//+------------------------------------------------------------------+
int CalcRSI(int rates_total,int prev_calculated)
{
   int minBars = MathMax(RSI1_Period, RSI2_Period);
   if(rates_total <= minBars) return(0);

   // re-apply colors if the chart background changed
   if((color)ChartGetInteger(0, CHART_COLOR_BACKGROUND) != g_lastBg)
      ApplyStyle();

   int limit = (prev_calculated == 0) ? rates_total - 1 : rates_total - prev_calculated;
   if(limit > rates_total - 1) limit = rates_total - 1;

   for(int i = limit; i >= 0; i--)
   {
      double r1 = iRSI(NULL, 0, RSI1_Period, RSI1_Price, i);
      double r2 = iRSI(NULL, 0, RSI2_Period, RSI2_Price, i);
      BufRSI1[i] = r1;
      BufRSI2[i] = r2;

      bool bothLow  = (r1 < Level_Lower && r2 < Level_Lower);
      bool bothHigh = (r1 > Level_Upper && r2 > Level_Upper);

      if(ShowShade && (bothLow || bothHigh))
      {
         ShadeHi[i] = MathMax(r1, r2);
         ShadeLo[i] = MathMin(r1, r2);
      }
      else
      {
         ShadeHi[i] = EMPTY_VALUE;
         ShadeLo[i] = EMPTY_VALUE;
      }
   }
   return(rates_total);
}
//+------------------------------------------------------------------+

int CalcMACD(int rates_total,int prev_calculated)
{
   int limit = rates_total - prev_calculated;
   if(limit > rates_total) limit = rates_total;
   if(prev_calculated > 0) limit++;

   for(int i = limit - 1; i >= 0; i--)
   {
      ShadeHi[i]   = iMACD(NULL, 0, FastEMA, SlowEMA, SignalPeriod, PRICE_CLOSE, MODE_MAIN, i);
      ShadeLo[i] = iMACD(NULL, 0, FastEMA, SlowEMA, SignalPeriod, PRICE_CLOSE, MODE_SIGNAL, i);

      BufRSI2[i]   = iMACD(NULL, 0, gRefFast, gRefSlow, gRefSignal, PRICE_CLOSE, MODE_MAIN, i);
      BufRSI1[i] = iMACD(NULL, 0, gRefFast, gRefSlow, gRefSignal, PRICE_CLOSE, MODE_SIGNAL, i);
   }

   return(rates_total);
}
//+------------------------------------------------------------------+

struct IBox { int x,y,w,h; };
bool ReadBox(string n,IBox &b){
   b.w=0;
   if(ObjectFind(0,n)!=0 || ObjectGetInteger(0,n,OBJPROP_TIMEFRAMES)==OBJ_NO_PERIODS) return false;
   b.x=(int)ObjectGetInteger(0,n,OBJPROP_XDISTANCE);
   b.y=(int)ObjectGetInteger(0,n,OBJPROP_YDISTANCE);
   b.w=(int)ObjectGetInteger(0,n,OBJPROP_XSIZE);
   b.h=(int)ObjectGetInteger(0,n,OBJPROP_YSIZE);
   return b.w>0 && b.h>0 && b.x>=0 && b.y>=0;
}
bool Overlaps(int x,int y,int w,int h,IBox &b){
   return b.w>0 && x<b.x+b.w && x+w>b.x && y<b.y+b.h && y+h>b.y;
}
void Layout(){
   int width=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   int limit=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   if(width<1 || limit<1) return;
   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi<72 || dpi>768) dpi=96;
   IBox ea,body,bar,hub,toggle,report;
   bool dock=ReadBox("RM9_TITLEBAR",ea);
   if(ReadBox("RM9_COMPACT",bar)) limit=MathMin(limit,bar.y);
   if(dock && ReadBox("RM9_BG",body)) ea.h=MathMax(ea.h,body.y+body.h-ea.y);
   ReadBox("DrawPanel_HubBg",hub);
   ReadBox("DrawPanel_Btn_Open",toggle);
   ReadBox("RM9_REPORT_FRAME",report);
   int w=MathMin(width,dock?ea.w:(int)MathRound(110*dpi/96.0));
   int head=MathMax(1,(int)MathRound(21*w/110.0));
   int controls=MathMax(4,(int)MathRound(42*w/110.0));
   int h=head+(techExpanded?1+controls:0);
   int x=dock?ea.x:MathMin(width-w,(int)MathRound(10*dpi/96.0));
   int y=dock?ea.y+ea.h+1:MathMax(0,MathMin(limit-h,(int)MathRound(170*dpi/96.0)));
   // Keep the exact bottom attachment whenever possible, then try the sides and top.
   int left=x,top=dock?ea.y:y,bottom=y;
   bool placed=false;
   for(int i=0;i<8;i++){
      if(i==1){x=left-w-1;y=MathMax(0,bottom-h-1);}
      if(i==2) x=left+w+1;
      if(i==3){x=left;y=top-h-1;}
      if(i==4) y=top-2*h-2-(int)MathRound(6*dpi/96.0);
      if(i==5){x=0;y=limit-h;}
      if(i==6){x=width-w;y=limit-h;}
      if(i==7){x=0;y=0;}
      if(x<0 || y<0 || x+w>width || y+h>limit) continue;
      if(Overlaps(x,y,w,h,ea) || Overlaps(x,y,w,h,hub) ||
         Overlaps(x,y,w,h,toggle) || Overlaps(x,y,w,h,report)) continue;
      placed=true;break;
   }

   if(!placed){
      if(techExpanded){techExpanded=false;Layout();return;}
      for(int n=0;n<4;n++)ObjectDelete(0,PREFIX+(string)n);
      return;
   }
   int state=(int)techView+(ichiVisible?4:0)+(techExpanded?8:0);
   bool intact=ObjectFind(0,PREFIX+"3")==0;
   if(techExpanded)for(int k=0;k<3;k++)if(ObjectFind(0,PREFIX+(string)k)<0)intact=false;
   if(cacheX==x&&cacheY==y&&cacheW==w&&cacheMode==state&&intact)return;
   cacheX=x;cacheY=y;cacheW=w;cacheMode=state;
   DrawButton(3,techExpanded?"TECH HUB  -":"TECH HUB  +",x,y,w,head,techExpanded);
   if(techExpanded){
      ObjectSetInteger(0,PREFIX+"3",OBJPROP_BGCOLOR,C'14,124,134');
      int cy=y+head+1;
      DrawButton(0,"ICHIMOKU",x,cy,w,controls/2,ichiVisible);
      DrawButton(1,"RSI",x,cy+controls/2+1,w/2,controls-controls/2-1,techView==DualRSI);
      DrawButton(2,"MACD",x+w/2,cy+controls/2+1,w-w/2,controls-controls/2-1,techView==MTF_MACD);
   }else{
      for(int j=0;j<3;j++)ObjectDelete(0,PREFIX+(string)j);
   }
   ChartRedraw();
}
void DrawButton(int id,string title,int x,int y,int w,int h,bool active){
 string n=PREFIX+(string)id;
 if(ObjectFind(0,n)<0){
   ObjectCreate(0,n,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,n,OBJPROP_ZORDER,1000001);
   ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,clrWhite);
 }
 ObjectSetString(0,n,OBJPROP_TEXT,title);
 ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
 ObjectSetInteger(0,n,OBJPROP_XSIZE,w);ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
 ObjectSetInteger(0,n,OBJPROP_BGCOLOR,active?Btn_Active_Color:Btn_Inactive_Color);
 ObjectSetInteger(0,n,OBJPROP_COLOR,active?clrWhite:clrBlack);
 for(int pt=8;pt>=1;pt--){
   uint tw=0,th=0;
   if(!TextSetFont("Arial Bold",-10*pt)||!TextGetSize(title,tw,th)||((int)tw<=w-4&&(int)th<=h-2)){
     ObjectSetInteger(0,n,OBJPROP_FONTSIZE,pt);break;
   }
 }
}
int cacheX=-1,cacheY=-1,cacheW=0,cacheMode=-1;
void PaintCloud(){
 int w=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS),h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
 int first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR),visible=(int)ChartGetInteger(0,CHART_WIDTH_IN_BARS);
 double top=WindowPriceMax(0),bottom=WindowPriceMin(0);
 if(w<2||h<2||top<=bottom||Bars<3||first<1||visible<1){dirty=true;return;}
 if(w!=cw||h!=ch||ObjectFind(0,LAYER)<0){
    layer.Destroy();
    if(!layer.CreateBitmapLabel(0,0,LAYER,0,0,w,h,COLOR_FORMAT_ARGB_NORMALIZE)){dirty=true;return;}
    ObjectSetInteger(0,LAYER,OBJPROP_BACK,true);
    ObjectSetInteger(0,LAYER,OBJPROP_SELECTABLE,false);
    ObjectSetInteger(0,LAYER,OBJPROP_HIDDEN,true);
    ObjectSetInteger(0,LAYER,OBJPROP_ZORDER,0);
    ObjectSetString(0,LAYER,OBJPROP_TOOLTIP,"\n");
    cw=w;ch=h;
 }
 layer.Erase(0);ComputeGrayShades();
 int a=MathMin(Bars-1,first),b=MathMax(0,a-visible+2);
 int ax,bx,yy;
 if(a<=b||!ChartTimePriceToXY(0,0,Time[a],top,ax,yy)||!ChartTimePriceToXY(0,0,Time[b],top,bx,yy)){dirty=true;return;}
 double step=(double)(bx-ax)/(a-b);
 int last=MathMax(0,first-visible-KijunPeriod-3);
 int prevX[7],prevY[7];ArrayInitialize(prevY,0);ArrayInitialize(prevX,-100000);
 double v[7];bool enabled[7];
 enabled[0]=ShowTenkan;enabled[1]=ShowKijun;enabled[2]=ShowCloud;enabled[3]=ShowCloud;
 enabled[4]=ShowChikou;enabled[5]=ShowHtfTenkan;enabled[6]=ShowHtfKijun;
 for(int i=MathMin(first+KijunPeriod+2,Bars-1);i>=last;i--){
   v[0]  = iIchimoku(NULL, 0, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_TENKANSEN, i);
      v[1]   = iIchimoku(NULL, 0, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_KIJUNSEN, i);
      v[2] = iIchimoku(NULL, 0, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_SENKOUSPANA, i);
      v[3] = iIchimoku(NULL, 0, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_SENKOUSPANB, i);
      v[4]  = iIchimoku(NULL, 0, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_CHIKOUSPAN, i);

      v[5]=v[6]=0;
   if(ShowHtfTenkan||ShowHtfKijun){
   int htfShift = iBarShift(Symbol(), HigherTimeframe, Time[i], false);
      if(htfShift>=0 && iBars(NULL,HigherTimeframe)>htfShift+1){
   int htfShiftPrev = htfShift + 1;

      double htfTenkanNow  = iIchimoku(NULL, HigherTimeframe, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_TENKANSEN, htfShift);
      double htfTenkanPrev = iIchimoku(NULL, HigherTimeframe, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_TENKANSEN, htfShiftPrev);
      double htfKijunNow   = iIchimoku(NULL, HigherTimeframe, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_KIJUNSEN, htfShift);
      double htfKijunPrev  = iIchimoku(NULL, HigherTimeframe, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_KIJUNSEN, htfShiftPrev);

      datetime htfBarStart = iTime(Symbol(), HigherTimeframe, htfShift);
      double htfBarSeconds = (double)PeriodSeconds(HigherTimeframe);
      double progress = (htfBarSeconds > 0) ? (double)(Time[i] - htfBarStart) / htfBarSeconds : 0;
      progress = MathMax(0.0, MathMin(1.0, progress));

      v[5] = htfTenkanPrev + (htfTenkanNow - htfTenkanPrev) * progress;
      v[6]  = htfKijunPrev  + (htfKijunNow  - htfKijunPrev)  * progress;
   }else {static uint retry=0;if(GetTickCount()-retry>1500){retry=GetTickCount();dirty=true;}} }
   for(int k=0;k<7;k++){
     if(!enabled[k]||v[k]==EMPTY_VALUE||v[k]==0){prevX[k]=-100000;continue;}
     int offset=(k==2||k==3)?KijunPeriod:k==4?-KijunPeriod:0;
     int x=(int)MathRound(ax+(a-i+offset)*step);
     int y=(int)MathRound(MathMax(-h,MathMin(2*h,(top-v[k])*h/(top-bottom))));
     if(k==2)continue;
     if(k==3){
       if(v[2]!=0&&v[2]!=EMPTY_VALUE){
          int y2=(int)MathRound(MathMax(-h,MathMin(2*h,(top-v[2])*h/(top-bottom))));
          layer.Line(x,y,x,y2,ColorToARGB(gCloudColor,155));
          if(step>=2)layer.Line(x+1,y,x+1,y2,ColorToARGB(gCloudColor,155));
       }
       continue;
     }
     if(prevX[k]!=-100000){
       int thick=k==6?3:(k==1||k==5)?2:1;
       for(int j=0;j<thick;j++)layer.Line(prevX[k],prevY[k]+j,x,y+j,ColorToARGB(k>=5?clrTurquoise:gGrayBase));
     }
     prevX[k]=x;prevY[k]=y;
   }
 }
 layer.Update();
}

