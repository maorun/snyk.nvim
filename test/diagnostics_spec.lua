describe('snyk diagnostics', function()
    local orig_job
    local orig_diag_set
    local orig_create_ns
    local orig_bufnr

    before_each(function()
        orig_job = package.loaded['plenary.job']
        orig_diag_set = vim.diagnostic.set
        orig_create_ns = vim.api.nvim_create_namespace
        orig_bufnr = vim.fn.bufnr
        package.loaded['maorun.snyk.diagnostics'] = nil
    end)

    after_each(function()
        package.loaded['plenary.job'] = orig_job
        package.loaded['maorun.snyk.diagnostics'] = nil
        vim.diagnostic.set = orig_diag_set
        vim.api.nvim_create_namespace = orig_create_ns
        vim.fn.bufnr = orig_bufnr
    end)

    it('should invoke node with index.js in performIaC', function()
        local captured_opts = nil
        local started = false

        package.loaded['plenary.job'] = {
            new = function(_, opts)
                captured_opts = opts
                return {
                    start = function()
                        started = true
                    end,
                }
            end,
        }

        vim.api.nvim_create_namespace = function()
            return 1
        end
        vim.fn.bufnr = function()
            return 1
        end
        vim.diagnostic.set = function() end

        local diagnostics = require('maorun.snyk.diagnostics')
        diagnostics.performIaC('/tmp/pod.yaml', 'pod.yaml', '/tmp/pod.yaml', {
            infrastructureAsCodeIssues = {
                {
                    severity = 'high',
                    msg = 'spec.containers[0].image',
                    documentation = 'https://example.com',
                    iacDescription = {
                        issue = 'issue',
                        impact = 'impact',
                        resolve = 'resolve',
                    },
                },
            },
        }, '/tmp/root')

        assert.is_true(started)
        assert.is_not_nil(captured_opts)
        assert.are.equal('node', captured_opts.command)
        assert.are.equal('/tmp/root', captured_opts.cwd)
        assert.are.same({
            'index.js',
            '/tmp/pod.yaml',
            'spec.containers[0].image',
        }, captured_opts.args)
    end)
end)
