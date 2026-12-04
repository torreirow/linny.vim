-- Regression tests for a missing or unusable document-title cache
-- Run with: nvim --headless -c "PlenaryBustedDirectory tests/ {minimal_init = 'tests/minimal_init.lua'}"

describe("document title cache", function()
  local function empty_vim_list()
    return vim.fn.json_decode('[]')
  end

  after_each(function()
    vim.g.linny_cache_index_docs_titles = nil
  end)

  it("falls back to the filename when the cache is unset", function()
    vim.g.linny_cache_index_docs_titles = nil
    assert.are.equal('note.md', vim.fn['linny#doc_title_from_index']('note.md'))
  end)

  it("falls back to the filename when the cache is not a dictionary", function()
    -- A truncated index decodes to v:null
    vim.g.linny_cache_index_docs_titles = vim.NIL
    assert.are.equal('note.md', vim.fn['linny#doc_title_from_index']('note.md'))

    -- A missing index used to leave an empty list in the cache
    vim.g.linny_cache_index_docs_titles = empty_vim_list()
    assert.are.equal('note.md', vim.fn['linny#doc_title_from_index']('note.md'))
  end)

  it("uses the title when the cache is a dictionary", function()
    vim.g.linny_cache_index_docs_titles = { ['note.md'] = 'A note' }
    assert.are.equal('A note', vim.fn['linny#doc_title_from_index']('note.md'))
  end)

  it("titlesForDocs survives a broken cache", function()
    vim.g.linny_cache_index_docs_titles = empty_vim_list()
    assert.are.same({ ['note.md'] = 'note.md' }, vim.fn['linny#titlesForDocs']({ 'note.md' }))
  end)

  it("partial_files_listing survives a broken cache", function()
    vim.g.linny_cache_index_docs_titles = empty_vim_list()
    vim.g.linny_path_wiki_content = vim.fn.tempname()
    vim.t.linny_menu_items = {}
    vim.t.linny_tasks_count = {}
    package.loaded['linny.menu.widgets'] = nil
    local widgets = require('linny.menu.widgets')
    assert.has_no.errors(function()
      widgets.partial_files_listing({ 'note.md' }, { sort = 'az' }, false)
    end)
  end)

  it("docs_titles returns a dictionary for an unreadable index", function()
    vim.g.linny_index_path = '/tmp/nonexistent_linny_test_path'
    assert.are.same({}, vim.fn['linny#docs_titles']())
  end)
end)
