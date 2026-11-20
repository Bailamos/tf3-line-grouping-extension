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

local function updateYAxis2(chart: BalanceChartData): nil
  local minimum: number = 0
  local maximum: number = 0
  local totals: {number} = {}
  for _, series in ipairs(chart.series) do
    for index, value in ipairs(series[2]) do
      totals[index] = (totals[index] or 0) + value
      minimum = math.min(minimum, totals[index])
      maximum = math.max(maximum, totals[index])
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

local function combineStackedBalanceChartResultsForLines(
  charts: {ChartResult}, includeCosts?: boolean
): BalanceChartData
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

  local xValues: {number} = {}
  local seenX: {number: boolean} = {}
  local amountsBySeries: {{number: number}} = {}
  local includedMarkers: {number: boolean} = {}
  local seriesCount = includeCosts and 2 or 1
  for i, chart in ipairs(charts) do
    for kind = 1, seriesCount do
      local amountsByX: {number: number} = {}
      amountsBySeries[i + (kind - 1) * #charts] = amountsByX
      local series = chart.series[kind]
      if series then
        for j, x in ipairs(series[1]) do
          amountsByX[x] = kind == 2 and math.abs(series[2][j]) or series[2][j]
          if not seenX[x] then
            seenX[x] = true
            xValues[#xValues + 1] = x
          end
        end
      end
    end

    for _, marker in ipairs(chart.xMarkers) do
      if not includedMarkers[marker] then
        includedMarkers[marker] = true
        result.xMarkers[#result.xMarkers + 1] = marker
      end
    end
  end

  table.sort(xValues)
  local barPositions = xValues
  if includeCosts then
    barPositions = {}
    for _, x in ipairs(xValues) do
      barPositions[#barPositions + 1] = x - 0.1
      barPositions[#barPositions + 1] = x + 0.1
    end
  end

  for i, amountsByX in ipairs(amountsBySeries) do
    local yValues: {number} = {}
    for j, x in ipairs(xValues) do
      local amount = amountsByX[x] or 0
      if includeCosts then
        local isIncome = i <= #charts
        yValues[2 * j - 1] = isIncome and amount or 0
        yValues[2 * j] = isIncome and 0 or amount
      else
        yValues[j] = amount
      end
    end
    result.series[i] = {barPositions, yValues}
  end

  table.sort(result.xMarkers)
  updateYAxis2(result)
  return result
end

return {
  combineBalanceChartResultsForLines = combineBalanceChartResultsForLines,
  combineStackedBalanceChartResultsForLines = combineStackedBalanceChartResultsForLines,
}
