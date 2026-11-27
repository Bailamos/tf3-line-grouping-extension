local function formatMoney(amount: number): string
  local sign = amount < 0 and "-" or "+"
  local absAmount = math.abs(amount)

  if absAmount < 1000 then
    return string.format("%s$%.0f", sign, absAmount)
  end

  if (absAmount < 1000000) then
    return string.format("%s$%.1fk", sign, absAmount / 1000)
  end

  return string.format("%s$%.2fmln", sign, absAmount / 1000000)
end

return {formatMoney = formatMoney}
