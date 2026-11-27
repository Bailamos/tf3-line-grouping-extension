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
  -- Return the first amount in the corresponding series, or nil when it has no data.
  getIncomeFromChart: function(chart: ChartResult): number
  getRunningCostsFromChart: function(chart: ChartResult): number
  -- Return the first income period index, or nil when the chart has no income points.
  getYearFromChart: function(chart: ChartResult): integer
end
