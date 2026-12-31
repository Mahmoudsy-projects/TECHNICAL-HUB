# Technical Hub for MetaTrader 4

Technical Hub 1.11 combines Ichimoku, Dual RSI, MACD and MTF candles in one MT4 indicator. RSI and MACD can run together. MACD has a separate reference view and divergence markers. Use the bottom toolbar to change candle timeframe and count. The panel can float independently or dock beside Risk Manager.

[راهنمای فارسی](docs/Guide-FA.md) · [Source](MT4/TechnicalHub_Lab_1.11.mq4) · [Changes](CHANGELOG.md) · [Previous version](README-1.02.md)

## Install

In MT4, open File → Open Data Folder. Copy TechnicalHub_Lab_1.11.mq4 from MT4 to MQL4/Indicators. Compile in MetaEditor, refresh Navigator and attach one copy to a demo chart. Remove the older instance first. No EA is required.

37 inputs remain. [22 former inputs](docs/hidden-defaults.txt) now use source defaults. Review chart controls after loading older presets. Compiled with zero errors and warnings.
