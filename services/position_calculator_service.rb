class PositionCalculatorService
  attr_reader :position, :product, :template

  def initialize(position, product, template)
    @position = position
    @product = product
    @template = template
  end

  def call
    return noloyalty_result if noloyalty?

    discount_percent, cashback_percent, type_desc = modifiers
    total = price * quantity
    discount_summ = total * (discount_percent / 100.0)
    amount_after_discount = total - discount_summ
    cashback_summ = (amount_after_discount * (cashback_percent / 100.0)).floor

    {
      id: position[:id],
      price: price,
      quantity: quantity,
      type: product&.type,
      value: product&.value&.to_s,
      type_desc: type_desc,
      discount_percent: discount_percent,
      discount_summ: discount_summ,
      cashback_summ: cashback_summ,
      total: total,
      total_after_discount: amount_after_discount,
      noloyalty: false
    }
  end

  private

  def price
    position[:price].to_f
  end

  def quantity
    position[:quantity].to_f
  end

  def noloyalty?
    product&.type == 'noloyalty'
  end

  def noloyalty_result
    total = price * quantity

    {
      id: position[:id],
      price: price,
      quantity: quantity,
      type: product&.type,
      value: product&.value&.to_s,
      type_desc: 'Не участвует в системе лояльности',
      discount_percent: 0.0,
      discount_summ: 0.0,
      cashback_summ: 0,
      total: total,
      total_after_discount: total,
      noloyalty: true
    }
  end

  def modifiers
    base_discount = template.discount.to_f
    base_cashback = template.cashback.to_f

    return [base_discount, base_cashback, nil] unless product

    case product.type
    when 'discount'
      [
        base_discount + product.value.to_f,
        base_cashback,
        "Дополнительная скидка #{product.value}%"
      ]
    when 'increased_cashback'
      [
        base_discount,
        base_cashback + product.value.to_f,
        "Дополнительный кэшбек #{product.value}%"
      ]
    else
      [base_discount, base_cashback, nil]
    end
  end
end
