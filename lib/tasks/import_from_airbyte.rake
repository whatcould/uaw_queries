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
        airbyte_source_id: source['sourceId']
      )
      db.save!
    end
  end

  desc 'Import streams'
  task import_streams: :environment do
    Database.all.each do |db|
      streams = AirbyteApi.fetch_streams(db.airbyte_source_id)
      streams.each do |data|
        stream = db.streams.find_or_initialize_by(name: data['streamName'])
        stream.namespace = data['streamnamespace']
        stream.field_count = data['propertyFields'].count
        stream.save!
      end
    end
  end

  desc 'Import passwords'
  task import_passwords: :environment do
    passwords_json = `openssl aes-128-cbc -d -K babb4a9f774ab853c96c2d653dfe544a -iv 00000000000000000000000000000000 -in "#{ENV['DBEAVER_DIR']}/credentials-config.json" | dd bs=1 skip=16 2>/dev/null`
    password_map = JSON.parse(passwords_json)

    sources = JSON.parse(File.read("#{ENV['DBEAVER_DIR']}/data-sources.json"))
    sources['connections'].each do |key, connection|
      db = Database.find_by(host: connection['configuration']['host'])
      next if !db

      db.password = password_map[key]['#connection']['password']
      db.save!
    end

  end
end