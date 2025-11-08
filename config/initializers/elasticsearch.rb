require 'elasticsearch'

ElasticsearchClient = Elasticsearch::Client.new(
  url: ENV.fetch('ELASTICSEARCH_URL', 'http://localhost:9200'),
  transport_options: { request: { timeout: 2 } }
)

# Create index with ngram analyzer for partial matches
begin
  unless ElasticsearchClient.indices.exists?(index: 'messages')
    ElasticsearchClient.indices.create(
      index: 'messages',
      body: {
        settings: {
          analysis: {
            analyzer: {
              body_ngram_analyzer: {
                tokenizer: 'body_ngram',
                filter: ['lowercase']
              }
            },
            tokenizer: {
              body_ngram: {
                type: 'ngram',
                min_gram: 2,
                max_gram: 10,
                token_chars: %w[letter digit]
              }
            }
          }
        },
        mappings: {
          properties: {
            application_token: { type: 'keyword' },
            chat_number:       { type: 'integer' },
            message_number:    { type: 'integer' },
            body:              { type: 'text', analyzer: 'body_ngram_analyzer' },
            created_at:        { type: 'date' }
          }
        }
      }
    )
  end
rescue => e
  Rails.logger.warn "Elasticsearch index init failed: #{e.message}"
end