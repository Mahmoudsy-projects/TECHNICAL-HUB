# Technical Hub for MetaTrader 4

**Version 1.02** · [راهنمای فارسی](docs/Guide-FA.md) · [Source](MT4/TechnicalHub_Lab_1.02.mq4) · [Changes](CHANGELOG.md)

Technical Hub puts multi-timeframe Ichimoku, Dual RSI and MACD behind one compact panel. Ichimoku stays on the price chart while RSI and MACD share a single oscillator pane. No separate indicator installation is needed.

## Install

1. In MT4, select **File → Open Data Folder**. Copy [TechnicalHub_Lab_1.02.mq4](MT4/TechnicalHub_Lab_1.02.mq4) into MQL4/Indicators.
2. Open the file in MT4 MetaEditor and press **F7**. The standard Canvas library is required for compilation. Only the resulting EX4 is needed at runtime.
3. Refresh **Indicators** in Navigator. Attach one copy to a demo chart. Remove older Technical Hub instances and the standalone Ichimoku toggle from that chart to avoid overlap.

## Use the panel

- **TECH HUB +** opens the controls. Click the header again or leave the panel idle for 60 seconds to collapse it. Active tools stay on.
- **ICHIMOKU** toggles the chart overlay independently.
- **RSI** uses two periods on the current timeframe. **MACD** displays current and reference curves. The reference approximates a higher timeframe by scaling periods on the current chart.
- Select the active oscillator again to shrink its pane to 8 pixels. The default open height is 130 pixels.

Technical Hub runs independently. With [Risk Manager EA and Executive Hub](https://github.com/Mahmoudsy-projects/RiskManager-EA/tree/dev/mt4-compact) on the same chart, it tries to dock below the EA. Each hub has its own idle timer.

## Verification

MT4 MetaEditor compiled 1.02 with zero errors and zero warnings. An offline test checked independent panel timers and confirmed that RSI remained open after both panels collapsed. See [test notes](docs/Verification.md). Appearance across all brokers, chart scales and Windows DPI settings has not been verified.
