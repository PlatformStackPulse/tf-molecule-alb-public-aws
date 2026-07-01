# Unit tests for tf-molecule-alb-public-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# They assert on plan-KNOWN values only (the tf-label id string), never
# on computed ARN/DNS values which are unknown under a mock provider.
#
# Run with:      terraform test -test-directory=tests/unit
# Run verbose:   terraform test -test-directory=tests/unit -verbose
# Run specific:  terraform test -test-directory=tests/unit -run "creates_when_enabled"

mock_provider "aws" {}

variables {
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  vpc_id             = "vpc-0123456789abcdef0"
  subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids = ["sg-0123456789abcdef0"]
  certificate_arn    = "arn:aws:acm:eu-west-2:123456789012:certificate/12345678-1234-1234-1234-123456789012"
}

# ---------------------------------------------------------------------------
# Test: module produces the expected tf-label id when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.id == "eg-test-thing"
    error_message = "Expected tf-label id 'eg-test-thing', got '${output.id}'"
  }
}

# ---------------------------------------------------------------------------
# Test: a distinct name element yields a distinct, plan-known tf-label id
# (guards against the id/label chain drifting)
# ---------------------------------------------------------------------------
run "id_tracks_name_element" {
  command = plan

  variables {
    name = "web"
  }

  assert {
    condition     = output.id == "eg-test-web"
    error_message = "Expected tf-label id 'eg-test-web', got '${output.id}'"
  }
}
