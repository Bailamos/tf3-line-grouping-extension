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
  -- Return the amount for the requested year, or nil if it is missing.
  getIncomeForYearFromChart: function(chart: ChartResult, year: integer, config: ChartConfig): number
  getRunningCostsForYearFromChart: function(chart: ChartResult, year: integer, config: ChartConfig): number
end
