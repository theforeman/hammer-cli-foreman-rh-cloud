require File.join(File.dirname(__FILE__), '../../test_helper')

describe 'insights inventory generate-report' do
  include ForemanTaskHelpers
  before do
    @cmd = %w[insights inventory generate-report]
  end
  let(:task_id) { '5' }
  let(:response) do
    {
      'id' => task_id,
      'state' => 'planned',
    }
  end

  it 'fails on missing organization-id' do
    api_expects_no_call
    result = run_cmd(@cmd)
    expected_error = 'please set one of options --organization-id, --organization, --organization-title'
    assert_equal(result.exit_code, HammerCLI::EX_SOFTWARE)
    assert_match(/#{expected_error}/, result.err)
  end

  it 'waits for the task by default' do
    api_expects(:inventory, :generate_report).with_params('organization_id' => 2).returns(response)
    expect_foreman_task(task_id).at_least_once
    params = ['--organization-id', '2']
    result = run_cmd(@cmd + params)
    assert_equal HammerCLI::EX_OK, result.exit_code
  end

  it 'waits for the task when no-upload is set' do
    api_expects(:inventory, :generate_report).with_params('organization_id' => 2, 'no_upload' => true).returns(response)
    expect_foreman_task(task_id).at_least_once
    params = ['--organization-id', '2', '--no-upload']
    result = run_cmd(@cmd + params)
    assert_equal HammerCLI::EX_OK, result.exit_code
  end

  it 'returns the task id without waiting when async is set' do
    api_expects(:inventory, :generate_report).with_params('organization_id' => 2).returns(response)
    params = ['--organization-id', '2', '--async']
    result = run_cmd(@cmd + params)
    assert_equal HammerCLI::EX_OK, result.exit_code
    assert_match(/Report generation started successfully, task id: #{task_id}/, result.out)
  end
end
