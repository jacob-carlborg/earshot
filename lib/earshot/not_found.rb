class Earshot::NotFound
  def self.response = [404, { "content-type" => "text/plain" }, ["Not found\n"]]
end
