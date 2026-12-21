class AirbyteApi
  BASE_PATH = '/api/public/v1'

  def self.fetch_sources
    api_request('sources')
  end

  def self.fetch_streams(source_id)
    api_request('streams', {sourceId: source_id})
  end

  def self.fetch_jobs(connection_id)
    api_request('jobs', {connectionId: connection_id, jobType: 'sync', createdAtStart: 2.months.ago.iso8601})
  end

  def self.fetch_connections
    connections = []
    offset = 0
    begin
      res = AirbyteApi.api_request('connections', {limit: 100, offset: offset})
      puts res.inspect
      connections << res['data']
      offset += 100
    end while res['next'].present?
    connections.flatten
  end

  def self.api_request(path, params = {})
    resp = client.get("#{BASE_PATH}/#{path}") do |req|
      req.params = params
    end
    resp.body
  end

  def self.client
    @@client ||= begin
      Faraday.new(ENV['AIRBYTE_URL']) do |c|
        c.adapter Faraday.default_adapter
        c.response :json, :content_type => /\bjson$/
        c.headers['accept'] = 'application/json'
        c.headers["authorization"] = "Bearer #{ENV['AIRBYTE_TOKEN']}"
        c.response :logger, Rails.logger
      end
    end
  end

end