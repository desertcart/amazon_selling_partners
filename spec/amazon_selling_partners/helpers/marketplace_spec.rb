# frozen_string_literal: true

require 'spec_helper'
require 'amazon_selling_partners/helpers/marketplace'

RSpec.describe AmazonSellingPartners::Helpers::Marketplace do
  # The region is put into the API host (sellingpartnerapi-<region>.amazon.com) and
  # looked up in Client::AWS_REGION_MAP to sign the request, so a marketplace with a
  # region the client doesn't know can't be reached at all.
  described_class::MARKETPLACES.each_key do |country_code|
    it "gives #{country_code} a region the client can sign for" do
      region = described_class.new(country_code:).region

      expect(AmazonSellingPartners::Client::AWS_REGION_MAP).to have_key(region)
    end
  end

  it 'puts Australia, Singapore and Japan in the Far East region' do
    regions = %w[AU SG JP].map { |country_code| described_class.new(country_code:).region }

    expect(regions).to all(eq('fe'))
  end

  it 'builds the Far East host for an Australian client' do
    region = described_class.new(country_code: 'AU').region
    client = AmazonSellingPartners::Client.new(region:)

    expect(client.asp_endpoint).to eq('https://sellingpartnerapi-fe.amazon.com')
  end

  it 'raises for a country without a marketplace' do
    expect { described_class.new(country_code: 'XX') }
      .to raise_error(AmazonSellingPartners::Errors::UnsupportedCountryCodeError)
  end
end
