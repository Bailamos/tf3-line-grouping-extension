local function copyValues(values: {number}): {number}
  local result: {number} = {}
  for index, value in ipairs(values) do
    result[index] = value
  end
  return result
end

local function niceStep(value: number): number
  local magnitude = 10 ^ math.floor(math.log(value) / math.log(10))
  local fraction = value / magnitude
  if fraction <= 1 then
    return magnitude
  end
  if fraction <= 2 then
    return 2 * magnitude
  end
  if fraction <= 5 then
    return 5 * magnitude
  end
  return 10 * magnitude
end

local function updateYAxis(chart: BalanceChartData): nil
  local minimum: number = 0
  local maximum: number = 0
  for _, series in ipairs(chart.series) do
    for _, value in ipairs(series[2]) do
      minimum = math.min(minimum, value)
      maximum = math.max(maximum, value)
    end
  end

  -- Leave 10% headroom and use readable 1/2/5-based tick intervals.
  local lower = minimum * 1.1
  local upper = maximum * 1.1
  if minimum == 0 and maximum == 0 then
    upper = 1
  end
  local step = niceStep((upper - lower) / 4)
  local firstTick = math.floor(lower / step)
  local lastTick = math.ceil(upper / step)
  chart.yRange = {firstTick * step, lastTick * step}
  chart.yMarkers = {}
  for tick = firstTick, lastTick do
    chart.yMarkers[#chart.yMarkers + 1] = tick * step
  end
end

local function combineBalanceChartResultsForLines(charts: {ChartResult}): BalanceChartData
  if #charts == 0 then
    return {
      xRange = {0, 1}, yRange = {0, 1}, series = {}, xMarkers = {}, yMarkers = {0, 0.5, 1}, numPotentialGroups = 0
    }
  end

  local first = charts[1]
  local result: BalanceChartData = {
    xRange = copyValues(first.xRange),
    yRange = copyValues(first.yRange),
    series = {},
    xMarkers = {},
    yMarkers = copyValues(first.yMarkers),
    numPotentialGroups = first.numPotentialGroups,
  }

  local totals: {{number: number}} = {}
  local includedMarkers: {number: boolean} = {}
  for _, chart in ipairs(charts) do
    for _, marker in ipairs(chart.xMarkers) do
      if not includedMarkers[marker] then
        includedMarkers[marker] = true
        result.xMarkers[#result.xMarkers + 1] = marker
      end
    end
    for seriesIndex, series in ipairs(chart.series) do
      if not totals[seriesIndex] then
        totals[seriesIndex] = {}
      end
      for index, bucket in ipairs(series[1]) do
        totals[seriesIndex][bucket] = (totals[seriesIndex][bucket] or 0) + series[2][index]
      end
    end
    result.xRange[1] = math.min(result.xRange[1], chart.xRange[1])
    result.xRange[2] = math.max(result.xRange[2], chart.xRange[2])
    result.numPotentialGroups = math.max(result.numPotentialGroups, chart.numPotentialGroups)
  end

  for seriesIndex, values in ipairs(totals) do
    local buckets: {number} = {}
    for bucket, _ in pairs(values) do
      buckets[#buckets + 1] = bucket
    end
    table.sort(buckets)
    local amounts: {number} = {}
    for index, bucket in ipairs(buckets) do
      amounts[index] = values[bucket]
    end
    result.series[seriesIndex] = {buckets, amounts}
  end

  table.sort(result.xMarkers)
  updateYAxis(result)
  return result
end

local function getAmountForYear(series: {{number}}, year: integer, config: ChartConfig): number
  if series and series[1] and series[2] then
    for index, bucket in ipairs(series[1]) do
      local yearLabel = api.engine.util.chart.getChartLabel(config, math.floor(bucket), false)
      if tonumber(yearLabel) == year then
        return series[2][index]
      end
    end
  end
  return nil
end

local function getIncomeForYearFromChart(chart: ChartResult, year: integer, config: ChartConfig): number
  return getAmountForYear(chart.series[1], year, config)
end

local function getRunningCostsForYearFromChart(chart: ChartResult, year: integer, config: ChartConfig): number
  return getAmountForYear(chart.series[2], year, config)
end

return {
  combineBalanceChartResultsForLines = combineBalanceChartResultsForLines,
  getIncomeForYearFromChart = getIncomeForYearFromChart,
  getRunningCostsForYearFromChart = getRunningCostsForYearFromChart,
}
