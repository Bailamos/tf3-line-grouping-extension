local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local color_util = ug_require("::/gui/main/color_util.tl") as ColorUtil
local styleutil = ug_require("::/gui/main/styleutil.tl") as StyleUtil
local lineGroupsUtil = ug_require("bailando_line_overview_extension::/gui/utils/line_groups.util.tl") as LineGroupsUtil
local entity_util = ug_require("::/scripts/entity_util.tl") as EntityUtil
local defaultColors = api.gui.genericRep.findAndGet("::/gui/main/default_colors.gres").data as DefaultColors
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local balanceChartUtil = ug_require("bailando_line_overview_extension::/gui/utils/balance_chart_util.tl")
  as BalanceChartUtil

local function getProfitSeriesForLineGroup(groupId: integer): {TreeNodeId}
  if groupId == nil or groupId == -1 then
    return nil
  end

  local groupLines = lineGroupsUtil.getLinesForGroup(groupId)
  local config: ChartConfig = api.type.ChartConfig.new()
  config.count = 5
  config.yStepScale = 1.5
  config.minCount = 1

  local getSeriesState: ReactStateT<BalanceChartData> = engine_react_util.useStepState(
    function(): BalanceChartData
      local lineCharts: {ChartResult} = {}
      for _, lineId in ipairs(groupLines) do
        local line = entity_util.makeEntityAndRevision(lineId).entity
        local lineAccountChart = api.engine.util.finance.getAccountChart(line, config)

        lineCharts[#lineCharts + 1] = lineAccountChart
      end

      local lineGroupAccountChart = balanceChartUtil.combineBalanceChartResultsForLines(lineCharts)
      return lineGroupAccountChart
    end
  )

  -- local labels = api.engine.util.chart.getChartLabel(config, math.floor(0), false)

  local accountChart = getSeriesState:old()
  local profit = accountChart.series[1][2]
  local profitChart = builtin.Series(
    {
      label = "Profit",
      type = "BAR",
      color = color_util.toVec4(defaultColors.Positive),
      lineWidth = 10.0,
      xValues = {0, 1},
      yValues = profit,
    }
  )

  local costs = accountChart.series[2][2]
  local costChart = builtin.Series(
    {
      label = "Running Costs",
      type = "BAR",
      color = color_util.toVec4(defaultColors.Negative),
      lineWidth = 10.0,
      xValues = {0, 1},
      yValues = costs,
    }
  )

  return {profitChart, costChart}
end

local LineGroupStatChart = react.RegisterRecipe(
  "LineGroupStatChart",
  function(selectedGroupIdState: ReactStateT<integer>): TreeNodeId
    local group = selectedGroupIdState:old()

    local chart = builtin.Chart(
      {
        meta = {
          class = "font-scale-body",
          styleSheet = styleutil.makeStyle(
            {
              size = {400, 180},
            }
          ),
        },
        xAxisLabelFormatter = function(value: number): string return tostring(2000 + value) end,
        yAxisLabelFormatter = function(value: number): string return api.util.formatMoney(math.floor(value)) end,
        xAxisMarkers = {0, 1},
        yAxisMarkers = {0, 1500, 3000, 4500},
        xAxisMin = 0,
        xAxisMax = 6,
        yAxisMin = 0,
        yAxisMax = 4500,
        series = getProfitSeriesForLineGroup(group),
      }
    )

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        children = {chart},
      }
    )
  end
)

return LineGroupStatChart
