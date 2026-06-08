require_relative 'position_calculator_service'

class LoyaltyCalculatorService
  attr_reader :user, :template

  def initialize(user)
    @user = user
    @template = user.template
  end

  def calculate_operation(positions)
    products = load_products(positions)

    calculated = positions.map do |pos|
      PositionCalculatorService.new(pos, products[pos[:id]], template).call
    end

    build_result(calculated)
  end

  private

  def load_products(positions)
    ids = positions.map { |p| p[:id] }.uniq
    Product.where(id: ids).as_hash(:id)
  end

  def build_result(positions)
    total_original = positions.sum { |p| p[:total] }
    total_discount = positions.sum { |p| p[:discount_summ] }
    total_cashback = positions.sum { |p| p[:cashback_summ] }

    allowed_summ = positions
                   .reject { |p| p[:noloyalty] }
                   .sum { |p| p[:total_after_discount] }

    {
      status: 200,
      user: {
        id: user.id,
        template_id: user.template_id,
        name: user.name,
        bonus: user.bonus.to_f
      },
      operation_id: nil,
      total: total_original - total_discount,
      positions: positions.map { |p| position_response(p) },
      discount: {
        summ: total_discount.to_f,
        value: percent(total_discount, total_original)
      },
      cashback: {
        existed_summ: user.bonus.to_f,
        allowed_summ: allowed_summ.to_f,
        value: percent(total_cashback, total_original),
        will_add: total_cashback.to_i
      }
    }
  end

  def percent(amount, total)
    return 0 if total.zero?

    ((amount / total.to_f) * 100).round(2)
  end

  def position_response(p)
    {
      id: p[:id],
      price: p[:price],
      quantity: p[:quantity],
      type: p[:type],
      value: p[:value],
      type_desc: p[:type_desc],
      discount_percent: p[:discount_percent],
      discount_summ: p[:discount_summ]
    }
  end
end
