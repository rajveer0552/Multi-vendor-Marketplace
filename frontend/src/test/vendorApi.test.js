import { describe, expect, it, vi } from 'vitest'

import { apiRequest } from '../api/client'

import {
  getVendorProfile,
  submitVendorApplication,
} from '../api/vendor'

import {
  getVendorApplications,
  getVendorApplication,
  approveVendorApplication,
  rejectVendorApplication,
} from '../api/admin'

vi.mock('../api/client', () => ({
  apiRequest: vi.fn(),
}))

describe('vendor API', () => {
  it('requests the current vendor profile', () => {
    getVendorProfile()

    expect(apiRequest).toHaveBeenCalledWith(
      '/vendor_profile',
    )
  })

  it('submits a vendor application', () => {
    const attributes = {
      store_name: 'Fresh Basket',
    }

    submitVendorApplication(attributes)

    expect(apiRequest).toHaveBeenCalledWith(
      '/vendor_profile',
      {
        method: 'POST',
        body: JSON.stringify({
          vendor_profile: attributes,
        }),
      },
    )
  })
})

describe('admin vendor API', () => {
  it('requests filtered applications', () => {
    getVendorApplications({
      status: 'pending',
      page: 2,
    })

    expect(apiRequest).toHaveBeenCalledWith(
      '/admin/vendor_profiles?status=pending&page=2',
    )
  })

  it('requests application details', () => {
    getVendorApplication(10)

    expect(apiRequest).toHaveBeenCalledWith(
      '/admin/vendor_profiles/10',
    )
  })

  it('approves a vendor application', () => {
    approveVendorApplication(10)

    expect(apiRequest).toHaveBeenCalledWith(
      '/admin/vendor_profiles/10/approve',
      {
        method: 'PATCH',
      },
    )
  })

  it('rejects a vendor application with a reason', () => {
    rejectVendorApplication(10, 'Incomplete details')

    expect(apiRequest).toHaveBeenCalledWith(
      '/admin/vendor_profiles/10/reject',
      {
        method: 'PATCH',
        body: JSON.stringify({
          rejection_reason: 'Incomplete details',
        }),
      },
    )
  })
})