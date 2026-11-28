require "spec"
require "../src/unsubscribe_rate_check"

describe UnsubscribeRateCheck do
  csv = "campaign,sent,unsubscribed,complaints\nA,1000,2,0\nB,1000,9,0\nC,1000,1,2\nD,1000,4,0\n"

  it "parses rows" do
    rows = UnsubscribeRateCheck.parse(csv)
    rows.size.should eq 4
    rows[1].unsub_rate.should eq 0.009
  end

  it "labels ok, watch and over against the limits" do
    rows = UnsubscribeRateCheck.parse(csv)
    rows.map(&.status(0.005, 0.001)).should eq ["ok", "over", "over", "watch"]
  end

  it "rejects bad input" do
    expect_raises(ArgumentError, "missing column: sent") { UnsubscribeRateCheck.parse("campaign,unsubscribed,complaints\nA,1,1\n") }
    expect_raises(ArgumentError, /exceed sent/) { UnsubscribeRateCheck.parse("campaign,sent,unsubscribed,complaints\nA,10,8,5\n") }
    expect_raises(ArgumentError, /non-numeric/) { UnsubscribeRateCheck.parse("campaign,sent,unsubscribed,complaints\nA,x,1,1\n") }
  end

  it "zero sent is zero rate" do
    UnsubscribeRateCheck::Row.new("Z", 0, 0, 0).unsub_rate.should eq 0.0
  end
end
