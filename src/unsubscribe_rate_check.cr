# Check unsubscribe and spam-complaint rates per campaign against limits you choose.
module UnsubscribeRateCheck
  VERSION = "1.0.0"

  struct Row
    getter campaign : String
    getter sent : Int32
    getter unsubscribed : Int32
    getter complaints : Int32

    def initialize(@campaign, @sent, @unsubscribed, @complaints)
    end

    def unsub_rate : Float64
      @sent == 0 ? 0.0 : @unsubscribed.to_f / @sent
    end

    def complaint_rate : Float64
      @sent == 0 ? 0.0 : @complaints.to_f / @sent
    end

    # "ok", "watch" (over 80% of a limit) or "over" (above a limit)
    def status(unsub_limit : Float64, complaint_limit : Float64) : String
      ratios = [unsub_rate / unsub_limit, complaint_rate / complaint_limit]
      worst = ratios.max
      worst > 1.0 ? "over" : (worst >= 0.8 ? "watch" : "ok")
    end
  end

  def self.parse(text : String) : Array(Row)
    lines = text.lines.map(&.strip).reject(&.empty?)
    raise ArgumentError.new("empty input") if lines.empty?
    head = lines.shift.split(",").map(&.strip)
    idx = %w(campaign sent unsubscribed complaints).map do |c|
      head.index(c) || raise ArgumentError.new("missing column: #{c}")
    end
    lines.map do |l|
      f = l.split(",").map(&.strip)
      begin
        r = Row.new(f[idx[0]], f[idx[1]].to_i, f[idx[2]].to_i, f[idx[3]].to_i)
      rescue ArgumentError
        raise ArgumentError.new("non-numeric count for #{f[idx[0]]}")
      end
      raise ArgumentError.new("unsubscribed + complaints exceed sent for #{r.campaign}") if r.unsubscribed + r.complaints > r.sent
      r
    end
  end

  def self.render(rows : Array(Row), unsub_limit : Float64, complaint_limit : Float64) : String
    String.build do |s|
      s << "campaign".ljust(22) << "sent".rjust(8) << "unsub".rjust(8) << "complaints".rjust(12) << "  status\n"
      rows.each do |r|
        s << r.campaign.ljust(22) << r.sent.to_s.rjust(8)
        s << ("%.2f%%" % (r.unsub_rate * 100)).rjust(8)
        s << ("%.3f%%" % (r.complaint_rate * 100)).rjust(12)
        s << "  " << r.status(unsub_limit, complaint_limit) << "\n"
      end
      s << "limits: unsubscribes #{"%.2f" % (unsub_limit * 100)}%, complaints #{"%.2f" % (complaint_limit * 100)}%\n"
    end
  end
end
