# frozen_string_literal: true

class Simulation
  def initialize(unit = 10)
    @unit = unit
    @bet = unit
    @level = 1
    @trials = 0
    @bankroll = 1000.00
    @price = nil
    @odds = nil
    simulate
  end

  WIN  = 0
  LOSE = 1
  BET_RESULT_WON = 'Won'
  BET_RESULT_LOST = 'Lost'

  def implied_probabilities
    {
      '1/1' => 0.5,
      '4/5' => 0.55,
      '1/2' => 0.66,
      '2/5' => 0.71
    }
  end

  def probability(price)
    @price = implied_probabilities[price]
  end

  def simulate
    while @bankroll > @bet
      simulate_bet
      @trials += 1
      if @bankroll >= 2 * @bankroll
        p 'You doubled your bankroll'
        break
      end
      if @bankroll < @bet
        p 'You lost your bankroll'
        break
      end
    end

    p "You went bankrupt after #{@trials} bets"
  end

  def simulate_bet
    @odds = random_odds
    @bet = next_bet_amount
    case probabalistic_result
    when WIN
      process_win
    when LOSE
      process_loss
    end
    @trials += 1
  end

  def odds_adjusted_bet_size
    (@unit * (1 / probability_implied_by_odds)).to_i
  end

  def probability_implied_by_odds
    implied_probabilities[@odds]
  end

  def status_summary
    p "trial: #{@trials}: implied win(%): #{implied_win_percentage_from_odds}% result: #{@bet_result} odds: #{@odds} bet amount: #{@bet} bankroll: $#{@bankroll.to_i}"
  end

  def process_loss
    @bet_result = BET_RESULT_LOST
    status_summary
    @bankroll -= @bet
    @level += 1
    @bet = next_bet_amount
  end

  def process_win
    @bet_result = BET_RESULT_WON
    status_summary
    @bankroll += @bet
    @bet = @unit
    @level = 1
  end

  def implied_probability_from_odds
    implied_probabilities[@odds]
  end

  def probabalistic_result
    implied_probability_from_odds > (rand(100) * 0.01) ? WIN : LOSE
  end

  def implied_win_percentage_from_odds
    (implied_probability_from_odds * 100).to_i
  end

  def random_odds
    implied_probabilities.keys[rand(implied_probabilities.size)]
  end

  def next_bet_amount
    if @level == 1
      @unit
    else
      @level * odds_adjusted_bet_size
    end
  end
end

Simulation.new
