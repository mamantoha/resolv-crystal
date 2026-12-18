require "spec"
require "../src/resolv"

class Resolv::DNS
  def txt_records_for_spec(response : Bytes) : Array(Resource::TXT)
    extract_txt_records(response)
  end

  def answer_txt_records_for_spec(response : Bytes) : Array(Resource::TXT)
    extract_answer_txt_records(response)
  end

  def authority_txt_records_for_spec(response : Bytes) : Array(Resource::TXT)
    extract_authority_txt_records(response)
  end

  def additional_txt_records_for_spec(response : Bytes) : Array(Resource::TXT)
    extract_additional_txt_records(response)
  end
end
