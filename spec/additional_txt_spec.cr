require "./spec_helper"

class Resolv::DNS
  def additional_txt_records_for_spec(response : Bytes) : Array(Resource::TXT)
    extract_additional_txt_records(response)
  end
end

describe Resolv::DNS do
  dns = Resolv::DNS.new("127.0.0.1")
  header = Bytes[0, 0, 0x81, 2, 0, 1, 0, 1, 0, 1, 0, 1]
  question = Bytes[1, 'x'.ord, 0, 0, 16, 0, 1]
  # Each record name points to the question name at offset 12.
  answer = Bytes[0xc0, 12, 0, 16, 0, 1, 0, 0, 0, 1, 0, 2, 1, 'a'.ord]
  authority = Bytes[0xc0, 12, 0, 16, 0, 1, 0, 0, 0, 1, 0, 2, 1, 'b'.ord]
  additional = Bytes[0xc0, 12, 0, 16, 0, 1, 0, 0, 0, 1, 0, 22] +
               Bytes[6] + "error:".to_slice + Bytes[14] + " unknown city.".to_slice
  response = header + question + answer + authority + additional

  it "returns TXT strings from the Additional section" do
    records = dns.additional_txt_records_for_spec(response)
    records.map(&.txt_data).should eq([["error:", " unknown city."]])
  end

  it "returns no records when the Additional section is empty" do
    header_without_additional = header.dup
    header_without_additional[11] = 0_u8
    packet = header_without_additional + question + answer + authority

    dns.additional_txt_records_for_spec(packet).should be_empty
  end

  it "returns no records when the Additional TXT data is truncated" do
    dns.additional_txt_records_for_spec(response[0, response.size - 1]).should be_empty
  end
end
