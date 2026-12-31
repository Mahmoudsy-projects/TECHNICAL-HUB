# راهنمای TECH HUB ۱٫۱۱ برای MT4

در Navigator از بخش Indicators گزینه Refresh را بزنید. از پوشه Technical Hub Lab 1.11 فایل TechnicalHub_Lab_1.11 را روی چارت قرار دهید. نسخه قبلی همین هاب را هم‌زمان روی همان چارت اجرا نکنید.

## نمایش و جابه‌جایی

با TECH HUB ابزارها را باز کنید. در حالت مستقل پنل را از دستگیره آن بکشید. در حالت متصل، دستگیره Risk Manager مجموعه را جابه‌جا می‌کند. پنل بعد از یک دقیقه بدون تعامل جمع می‌شود.

## کندل تایم بالاتر

MTF CANDLE را فعال کنید. نوار انتخاب زمان در پایین چارت، بالای بخش BEH قرار دارد. برای تغییر زمان نمایش یکی از M15، M30، H1 یا H4 را بزنید. گزینه‌های بیشتر زیر سه‌نقطه هستند. با منفی و مثبت تعداد کندل‌ها را تغییر دهید. تایم‌فریم چارت اصلی ثابت می‌ماند.

## اسیلاتورها

RSI و MACD را می‌توانید جداگانه یا هم‌زمان روشن کنید. با دکمه‌های منفی و مثبت ارتفاع نمایش را تنظیم کنید. برای تغییر دوره‌ها و سطوح RSI به Inputs بروید.

در MACD با MTF نمایش تایم مرجع و با DIV نشانگرهای واگرایی را تغییر دهید. برای مقایسه چارت پنج‌دقیقه با یک‌ساعته، MACDReference را روی H1 بگذارید. ReferenceBars تعداد کندل‌های مرجع را تعیین می‌کند. در دو بخش تعداد کندل و مقیاس زمان می‌تواند متفاوت باشد. برای مقایسه، زمان کندل‌ها را ملاک بگیرید.

## ایچیموکو

ICHIMOKU را روی پنل روشن کنید. ShowCloud ابر و ShowHtfTenkan و ShowHtfKijun خطوط تایم بالاتر را کنترل می‌کنند. HigherTimeframe مربوط به ایچیموکو است و تایم مرجع MACD جداگانه تنظیم می‌شود.

## تغییرات نسبت به ۱٫۱۰

تعداد ورودی‌ها از ۵۹ به ۳۷ رسید. تنظیمات دیباگ، کنتراست، برخی رنگ‌ها و وضعیت اولیه نمایش از فهرست کنار رفتند.

## ورودی‌های قابل ویرایش و پیش‌فرض سورس (37)

- RSI1_Period = 5
- RSI2_Period = 14
- RSI1_Price = PRICE_CLOSE
- RSI2_Price = PRICE_CLOSE
- Level_Upper = 70.0
- Level_Lower = 30.0
- Level_Upper2 = 80.0
- Level_Lower2 = 20.0
- ShowShade = true
- ShadeColor = C'170,115,135'
- FastEMA = 12
- SlowEMA = 26
- SignalPeriod = 9
- MACDColor = clrDodgerBlue
- SignalColor = clrRed
- TenkanPeriod = 9
- KijunPeriod = 26
- SenkouSpanBPeriod = 52
- ShowTenkan = true
- ShowKijun = true
- ShowCloud = true
- ShowChikou = false
- ShowHtfTenkan = true
- ShowHtfKijun = true
- HigherTimeframe = PERIOD_H1
- MTFCP_GapPx = 270
- MTFCP_SlotWidthPx = 52
- MTFCP_ShowCountdown = true
- MTFCP_ShowLiveConnector = true
- MTFCP_ConnectorSource = CONN_SRC_LAST_CLOSED
- MTFCP_DimHistorical = true
- MTFCP_AutoEnableChartShift = true
- ReferenceWindowOnly = false
- MACDReference = PERIOD_CURRENT
- ReferenceBars = 100
- ReferenceHeightPercent = 50
- PivotBars = 2

## موارد ثابت‌شده (22)

مقادیر سفارشی این موارد از فایل تنظیمات قبلی اعمال نمی‌شوند. برای گزینه‌هایی که دکمه دارند، وضعیت را روی خود پنل بررسی کنید.

- RSI1_Width = 2
- RSI2_Width = 3
- AutoContrast = true
- RSI1_ManualColor = C'200,200,200'
- RSI2_ManualColor = C'70,70,70'
- ShadeWidth = 4
- StartVisible = false
- Btn_Active_Color = C'44,85,165'
- Btn_Inactive_Color = C'242,242,242'
- MTFCP_BodyWidthRatio = 0.65
- MTFCP_BullColorInp = clrNONE
- MTFCP_BearColorInp = clrNONE
- MTFCP_LabelColorInp = clrNONE
- MTFCP_HistoricalColorInp = clrNONE
- MTFCP_EnsureContrast = true
- MTFCP_ContrastMinDiff = 45
- MTFCP_ContrastShift = 90
- MTFCP_Debug = false
- ShowMACD_MTF = true
- StartView = Closed
- OpenHeight = 130
- ShowDivergence = true
