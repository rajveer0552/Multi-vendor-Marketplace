import StatusBadge from './StatusBadge'

export default function VendorProfileDetails({ profile }) {
  const fields = [
    ['Business Name', profile.business_name],
    ['Store Name', profile.store_name],
    ['Business Email', profile.business_email],
    ['Phone Number', profile.phone_number],
    ['Address', profile.address],
    ['City', profile.city],
    ['State', profile.state],
    ['Country', profile.country],
    ['Postal Code', profile.postal_code],
  ]

  return (
    <div className="card shadow-sm mb-4">
      <div className="card-body p-4">
        <div className="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-4">
          <h4 className="mb-0">Business Information</h4>
          <StatusBadge status={profile.status} />
        </div>

        <div className="row g-4">
          {fields.map(([label, value]) => (
            <div className="col-md-6" key={label}>
              <div className="text-muted small">
                {label}
              </div>

              <div className="fw-semibold text-break">
                {value}
              </div>
            </div>
          ))}

          <div className="col-12">
            <div className="text-muted small">
              Business Description
            </div>

            <p className="vendor-description mb-0">
              {profile.description}
            </p>
          </div>

          {profile.reviewed_at && (
            <div className="col-md-6">
              <div className="text-muted small">
                Reviewed At
              </div>

              <div>
                {new Date(
                  profile.reviewed_at,
                ).toLocaleString()}
              </div>
            </div>
          )}
        </div>

        {profile.rejection_reason && (
          <div className="alert alert-danger mt-4 mb-0">
            <strong>Rejection Reason</strong>

            <p className="mb-0 mt-1">
              {profile.rejection_reason}
            </p>
          </div>
        )}
      </div>
    </div>
  )
}