const PHONE_REGEX = /^(\+91)?[6-9][0-9]{9}$/
const POSTAL_CODE_REGEX = /^[0-9]{6}$/

export function validateAddressForm(values) {
  const errors = {}

  if (!values.full_name?.trim()) {
    errors.full_name = 'Full name is required'
  } else if (values.full_name.trim().length > 100) {
    errors.full_name = 'Full name must be 100 characters or fewer'
  }

  if (!values.phone?.trim()) {
    errors.phone = 'Phone number is required'
  } else if (!PHONE_REGEX.test(values.phone.trim())) {
    errors.phone = 'Enter a valid Indian mobile number (e.g. 9876543210 or +919876543210)'
  }

  if (!values.address_line_1?.trim()) {
    errors.address_line_1 = 'Address line 1 is required'
  } else if (values.address_line_1.trim().length > 255) {
    errors.address_line_1 = 'Address line 1 must be 255 characters or fewer'
  }

  if (values.address_line_2 && values.address_line_2.length > 255) {
    errors.address_line_2 = 'Address line 2 must be 255 characters or fewer'
  }

  if (!values.city?.trim()) {
    errors.city = 'City is required'
  } else if (values.city.trim().length > 100) {
    errors.city = 'City must be 100 characters or fewer'
  }

  if (!values.state?.trim()) {
    errors.state = 'State is required'
  } else if (values.state.trim().length > 100) {
    errors.state = 'State must be 100 characters or fewer'
  }

  if (!values.postal_code?.trim()) {
    errors.postal_code = 'Postal code is required'
  } else if (!POSTAL_CODE_REGEX.test(values.postal_code.trim())) {
    errors.postal_code = 'Enter a valid 6-digit Indian PIN code'
  }

  if (!values.country?.trim()) {
    errors.country = 'Country is required'
  } else if (values.country.trim() !== 'IN') {
    errors.country = 'Only Indian addresses (IN) are supported'
  }

  return errors
}

export function isAddressFormValid(values) {
  return Object.keys(validateAddressForm(values)).length === 0
}
