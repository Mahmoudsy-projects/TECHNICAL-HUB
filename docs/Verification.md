# MT4 verification · 1.02

The source was compiled in MT4 MetaEditor with no errors or warnings. The [offline trace](idle-results.txt) comes from instrumented test copies on an isolated EURUSD M5 chart with trading disabled. Times are elapsed milliseconds from the start of the test script, sampled periodically.

| Time (ms) | Observation |
|---:|---|
| 1,344 | Both panels open |
| 7,172 | RSI selected, pane at 130 px |
| 61,844 | Executive Hub collapsed, Technical Hub still open |
| 67,672 | Both panels collapsed, RSI pane still at 130 px |

The exec column reports visibility flags for Executive Hub’s compact button (511 when visible). The tech column records the RSI button’s window index (-1 when absent). The main column tracks the TECH HUB header. The pane column measures oscillator height in pixels.

The timer test does not measure chart overlay accuracy, live feed latency or CPU load. Check the overlay against the standalone indicator on a separate chart with matching inputs and history.
