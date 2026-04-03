# frozen_string_literal: true

class Simulation
  def initialize(unit = 2)
    @unit = unit
    @bet = unit
    @level = 1
    @trials = 0
    @bankroll = 100.00
    @price = nil
    simulate
  end

  WIN  = 0
  LOSE = 1

  def implied_probabilities
    {
      '1' => 0.5,
      '4/5' => 0.5,
      '1/2' => 0.66,
      '2/5' => 0.71
    }
  end

  def probability(price)
    @price = implied_probabilities[price]
  end

  def payout(price)
    @bet * (1 / probability(price))
  end

  def simulate
    while @bankroll > @bet
      simulate_bet
      @trials += 1
    end
    p "You went bankrupt after #{@trials} bets"
  end

  def simulate_bet
    price = random_price
    @bet = bet_amount(price)
    case probabalistic_result(price)
    when WIN
      process_win
    when LOSE
      process_loss
    end
    @trials += 1
  end

  def odds_adjusted_bet_size(price)
    (@unit * (1 / probability(price))).to_i
  end

  def process_loss
    p "Lost: #{status_summary}"
    @bankroll -= @bet
    @level += 1
    @bet = bet_amount(random_price)
  end

  def process_win
    p "Win: #{status_summary}"
    @bankroll += @bet
    @bet = @unit
    @level = 1
  end

  def probabalistic_result(price)
    probability(price) > rand(100) * 0.01 ? WIN : LOSE
  end

  def status_summary
    p "#{@trials}. Level: #{@level} current bet: #{@bet} bankroll: #{@bankroll}"
  end

  def random_price
    implied_probabilities.keys[rand(implied_probabilities.size)]
  end

  def bet_amount(price)
    if @level == 1
      @unit
    else
      @level * odds_adjusted_bet_size(price)
    end
  end
end

Simulation.new
