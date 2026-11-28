require "./unsubscribe_rate_check"

args = ARGV.dup
if args.empty? || args.includes?("-h") || args.includes?("--help")
  STDERR.puts "usage: unsubscribe-rate-check campaigns.csv [--max-unsub 0.5] [--max-complaints 0.1]  (limits in percent)\n" \
              "CSV columns: campaign, sent, unsubscribed, complaints. More: https://www.onegtmlab.dev/glossary/email-deliverability"
  exit 2
end
file = args.shift
unsub = 0.5
comp = 0.1
begin
  until args.empty?
    flag = args.shift
    val = args.shift? || raise ArgumentError.new("#{flag} needs a value")
    case flag
    when "--max-unsub"      then unsub = val.to_f
    when "--max-complaints" then comp = val.to_f
    else                         raise ArgumentError.new("unknown option #{flag}")
    end
  end
  raise ArgumentError.new("limits must be above 0") if unsub <= 0 || comp <= 0
  rows = UnsubscribeRateCheck.parse(File.read(file))
  print UnsubscribeRateCheck.render(rows, unsub / 100, comp / 100)
rescue ex : ArgumentError | File::NotFoundError
  STDERR.puts "error: #{ex.message}"
  exit 1
end
