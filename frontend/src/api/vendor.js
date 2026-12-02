import { apiRequest } from './client'

export function getVendorProfile() {
  return apiRequest('/vendor_profile')
}

export function submitVendorApplication(attributes) {
  return apiRequest('/vendor_profile', {
    method: 'POST',
    body: JSON.stringify({
      vendor_profile: attributes,
    }),
  })
}