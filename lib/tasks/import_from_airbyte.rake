namespace :airbyte do

  desc 'Import databases'
  task import_databases: :environment do
    sources = AirbyteApi.fetch_sources
    sources['data'].each do |source|
      db = Database.find_or_initialize_by(name: source['name'])
      db.assign_attributes(
        host: source['configuration']['host'],
        port: source['configuration']['port'],
        database_name: source['configuration']['database'],
        user: source['configuration']['username'],
        airbyte_source_id: source['sourceId'],
        airbyte_connection_id: source['connectionId']
      )
      db.save!
    end
  end

  desc 'Import streams'
  task import_streams: :environment do
    Database.active.all.each do |db|
      streams = AirbyteApi.fetch_streams(db.airbyte_source_id)
      streams.each do |data|
        stream = db.streams.find_or_initialize_by(name: data['streamName'], namespace: data['streamnamespace'])
        stream.field_count = data['propertyFields'].count
        stream.save!
      end
    end
  end

  desc 'Sync Connections'
  task sync_connections: :environment do
    connections = AirbyteApi.fetch_connections
    connections.each do |batch|
      database = Database.active.find_by(airbyte_source_id: batch['sourceId'])
      next if ! database
      database.update(airbyte_connection_id: batch['connectionId'])
      batch['configurations']['streams'].each do |stream_hash|
        stream = database.streams.find_by!(name: stream_hash['name'], namespace: stream_hash['namespace'])
        stream.update_column(:active, true)
      end
    end
  end

  desc 'Update sync timings'
  task sync_timings: :environment do
    Database.active.all.each do |db|
      jobs = AirbyteApi.fetch_jobs(db.airbyte_connection_id)['data']
      jobs = jobs.select{|job| job['status'] == 'succeeded'}
      jobs = jobs.reverse[0..1]
      duration = jobs.collect{|job| ActiveSupport::Duration.parse(job['duration']).to_i }.sum.to_f / jobs.length
      row_average = jobs.collect{|job| job['rowsSynced']}.sum.to_f / jobs.length
      db.update(recent_sync_seconds: duration, rows_synced: row_average)
      puts "Updated #{db.name} with seconds #{duration}, rows #{row_average}"
    end
  end

  desc 'Import passwords'
  task import_passwords: :environment do
    passwords_json = `openssl aes-128-cbc -d -K babb4a9f774ab853c96c2d653dfe544a -iv 00000000000000000000000000000000 -in "#{ENV['DBEAVER_DIR']}/credentials-config.json" | dd bs=1 skip=16 2>/dev/null`
    password_map = JSON.parse(passwords_json)

    sources = JSON.parse(File.read("#{ENV['DBEAVER_DIR']}/data-sources.json"))
    sources['connections'].each do |key, connection|
      db = Database.find_by(host: connection['configuration']['host'])
      if ! db
        puts "==== Missing #{connection['configuration']['host']}"
      end
      next if !db
      next if db.password?

      db.password = password_map[key]['#connection']['password']
      db.save!
    end;nil

  end
end