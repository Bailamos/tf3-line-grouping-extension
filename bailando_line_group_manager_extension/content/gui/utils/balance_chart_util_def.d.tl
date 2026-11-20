global record BalanceChartData
  xRange: {number}
  yRange: {number}
  series: {{{number}}}
  xMarkers: {number}
  yMarkers: {number}
  numPotentialGroups: integer
end

global record BalanceChartUtil
  combineBalanceChartResultsForLines: function(charts: {ChartResult}): BalanceChartData
  combineStackedBalanceChartResultsForLines: function(charts: {ChartResult}, includeCosts?: boolean): BalanceChartData
end
