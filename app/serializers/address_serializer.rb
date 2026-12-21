# frozen_string_literal: true

class AddressSerializer
  def initialize(address)
    @address = address
  end

  def as_json(*)
    {
      id: @address.id,
      full_name: @address.full_name,
      phone: @address.phone,
      address_line_1: @address.address_line_1,
      address_line_2: @address.address_line_2,
      city: @address.city,
      state: @address.state,
      postal_code: @address.postal_code,
      country: @address.country,
      default_shipping: @address.default_shipping,
      default_billing: @address.default_billing,
      created_at: @address.created_at,
      updated_at: @address.updated_at
    }
  end
end
