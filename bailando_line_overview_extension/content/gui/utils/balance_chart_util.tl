local function combineBalanceChartResultsForLines(_charts: {ChartResult}): BalanceChartData
  -- Placeholder data until aggregation is implemented. Each call owns its arrays.
  return {
    xRange = {0, 1},
    yRange = {0, 3000},
    series = {
      {{0, 1}, {2000, 3000}},
      {{0, 1}, {1000, 1500}},
    },
    xMarkers = {0, 1},
    yMarkers = {0, 1500, 3000},
    numPotentialGroups = 2,
  }
end

return {combineBalanceChartResultsForLines = combineBalanceChartResultsForLines}
