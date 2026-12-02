import { apiRequest } from './client'

export function getVendorApplications({
  status = '',
  page = 1,
} = {}) {
  const params = new URLSearchParams()

  if (status) {
    params.set('status', status)
  }

  params.set('page', String(page))

  return apiRequest(
    `/admin/vendor_profiles?${params.toString()}`,
  )
}

export function getVendorApplication(id) {
  return apiRequest(`/admin/vendor_profiles/${id}`)
}

export function approveVendorApplication(id) {
  return apiRequest(
    `/admin/vendor_profiles/${id}/approve`,
    {
      method: 'PATCH',
    },
  )
}

export function rejectVendorApplication(id, reason) {
  return apiRequest(
    `/admin/vendor_profiles/${id}/reject`,
    {
      method: 'PATCH',
      body: JSON.stringify({
        rejection_reason: reason,
      }),
    },
  )
}