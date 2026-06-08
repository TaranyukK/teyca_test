class SubmitOperationService
  attr_reader :operation, :user, :write_off

  def initialize(operation, write_off)
    @operation = operation
    @user = User[operation.user_id]
    @write_off = write_off.to_f
  end

  def call
    validate!

    new_check_summ = [operation.check_summ - write_off, 0].max
    new_cashback = calculate_cashback(new_check_summ)

    {
      status: 200,
      message: 'Данные успешно обработаны!',
      operation: {
        user_id: user.id,
        cashback: new_cashback,
        cashback_percent: operation.cashback_percent.to_f,
        discount: operation.discount.to_f,
        discount_percent: operation.discount_percent.to_f,
        write_off: write_off,
        check_summ: new_check_summ
      }
    }
  end

  private

  def validate!
    raise 'Операция уже подтверждена!' if operation.done

    if write_off.negative? ||
       write_off > operation.allowed_write_off ||
       write_off > user.bonus
      raise 'Неверная сумма списания!'
    end
  end

  def update_user_and_operation(new_cashback, new_check_summ)
    DB.transaction do
      user.update(bonus: user.bonus - write_off + new_cashback)

      operation.update(
        write_off: write_off,
        check_summ: new_check_summ,
        cashback: new_cashback,
        done: true
      )
    end
  end

  def calculate_cashback(new_check_summ)
    return 0 if operation.check_summ.zero?

    ratio = new_check_summ / operation.check_summ.to_f
    (ratio * operation.cashback).floor
  end
end
