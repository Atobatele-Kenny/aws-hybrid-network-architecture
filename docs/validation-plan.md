# Validation plan

1. Run terraform fmt -check -recursive and terraform validate after initialization.
2. Review Terraform plan in an isolated account before any apply.
3. Verify attachment state, route associations, propagation and VPC return routes.
4. Test authorized connectivity and explicitly denied paths.
5. Verify both IPsec tunnels and BGP sessions independently.
6. Withdraw one path and measure recovery; restore and repeat for the other path.
7. Record observed results and destroy temporary resources after approval.

No live validation has been performed.
