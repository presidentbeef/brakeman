require_relative "../test"

class Rails8Tests < Minitest::Test
  include BrakemanTester::FindWarning
  include BrakemanTester::CheckExpected

  def report
    @@report ||=
      Date.stub :today, Date.parse("2024-05-13") do
        BrakemanTester.run_scan "rails8", "Rails 8", run_all_checks: true, use_prism: false
      end
  end

  def expected
    @@expected ||= {
      controller: 0,
      model:      0,
      template:   3,
      warning:    16
    }
  end

  def test_dangerous_eval_1
    assert_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      fingerprint: "00a0720a22562960da1d793140ccae5987da210d45fb8478daabad13a5901130",
      warning_type: "Dangerous Eval",
      line: 7,
      message: /^Dynamic\ code\ evaluation/,
      confidence: 2,
      relative_path: "lib/evals.rb",
      code: s(:call, nil, :eval, s(:call, nil, :anything)),
      user_input: nil
  end

  def test_dangerous_eval_2
    assert_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      fingerprint: "c9b3bb7b8898b84a0d82bf59a110b8259d4a7796a092aecda9910c8a02d7ae5e",
      warning_type: "Dangerous Eval",
      line: 4,
      message: /^Dynamic\ string\ evaluated\ as\ code/,
      confidence: 2,
      relative_path: "lib/evals.rb",
      code: s(:call, nil, :instance_eval, s(:dstr, "interpolated ", s(:evstr, s(:call, nil, :string)), s(:str, " - warning"))),
      user_input: nil
  end

  def test_dangerous_eval_3
    assert_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      fingerprint: "6e08d62e8ad637151c2d28872e9e55fd872d4ae19ba511f72d80be7525f1509c",
      warning_type: "Dangerous Eval",
      line: 17,
      message: /^Dynamic\ string\ evaluated\ as\ code/,
      confidence: 2,
      relative_path: "lib/evals.rb",
      code: s(:call, nil, :eval, s(:dstr, "interpolate ", s(:evstr, s(:lvar, :something)))),
      user_input: nil
  end

  def test_dangerous_eval_4
    assert_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      fingerprint: "3f08e08ea36320517ee869bd7f6f6f150efe38f6e02667f5907e9964881b46be",
      warning_type: "Dangerous Eval",
      line: 32,
      message: /^Dynamic\ string\ evaluated\ as\ code/,
      confidence: 2,
      method: :"self.defs_eval",
      relative_path: "lib/evals.rb",
      code: s(:call, nil, :eval, s(:dstr, "foo ", s(:evstr, s(:lvar, :string)))),
      user_input: nil
  end

  def test_dangerous_eval_5
    assert_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      fingerprint: "a4284b65b029c04b9e786bf70d7a1bb88a9e7d35a4c0258b0e0e7f8011524994",
      warning_type: "Dangerous Eval",
      line: 37,
      message: /^Dynamic\ string\ evaluated\ as\ code/,
      confidence: 2,
      method: :"Object.object_defs_eval",
      relative_path: "lib/evals.rb",
      code: s(:call, nil, :eval, s(:dstr, "foo ", s(:evstr, s(:lvar, :string)))),
      user_input: nil
  end

  def test_dangerous_eval_6
    assert_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      fingerprint: "bcd52e91053d1e52c90c9a30992e255bb5602e6f06740b9473e1c4b0b6110430",
      warning_type: "Dangerous Eval",
      line: 41,
      message: /^Dynamic\ string\ evaluated\ as\ code/,
      confidence: 2,
      method: :"@ivar.ivar_def_eval",
      relative_path: "lib/evals.rb",
      code: s(:call, nil, :eval, s(:dstr, "foo ", s(:evstr, s(:lvar, :string)))),
      user_input: nil
  end

  def test_dangerous_eval_7
    assert_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      fingerprint: "a261e54367af8c1621ab2612ca8b7d0c67f67edb46295aeb3a68ca90035b29f6",
      warning_type: "Dangerous Eval",
      line: 46,
      message: /^Dynamic\ string\ evaluated\ as\ code/,
      confidence: 2,
      method: :"lvar.lvar_def_eval",
      relative_path: "lib/evals.rb",
      code: s(:call, nil, :eval, s(:dstr, "foo ", s(:evstr, s(:lvar, :string)))),
      user_input: nil
  end

  def test_plain_marshal_load_weak_warning
    assert_warning check_name: "Deserialize",
      type: :warning,
      warning_code: 25,
      fingerprint: "458ac9bba693eae0b1d311627d59101dceac803c578bd1da7d808cb333c75068",
      warning_type: "Remote Code Execution",
      line: 6,
      message: /^Use\ of\ `Marshal\.load`\ may\ be\ dangerous/,
      confidence: 2,
      relative_path: "app/controllers/application_controller.rb",
      code: s(:call, s(:const, :Marshal), :load, s(:call, nil, :something)),
      user_input: nil
  end

  def test_dangerous_eval_plain_strings
    assert_no_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      warning_type: "Dangerous Eval",
      line: 22,
      message: /^Dynamic\ string\ evaluated\ as\ code/,
      confidence: 2,
      relative_path: "lib/evals.rb"
      # code: s(:call, nil, :class_eval, s(:dstr, "        def method_that_is_", s(:evstr, s(:lit, :BRAKEMAN_SAFE_LITERAL)), s(:str, "\n          puts suffix\n        end\n"))),
  end

  def test_cross_site_scripting_render_model_partial
    assert_warning check_name: "CrossSiteScripting",
      type: :template,
      warning_code: 2,
      fingerprint: "08a968d826da16ddaffcf8393d6ed50d30a3caea4b625dabf888a5a8b699453d",
      warning_type: "Cross-Site Scripting",
      line: 4,
      message: /^Unescaped\ model\ attribute/,
      confidence: 0,
      relative_path: "app/views/users/_user.html.erb",
      code: s(:call, s(:call, s(:const, :User), :new, s(:call, nil, :user_params)), :name),
      user_input: nil
  end

  def test_cross_site_scripting_render_model_as_collection
    assert_warning check_name: "CrossSiteScripting",
      type: :template,
      warning_code: 2,
      fingerprint: "27817dcbdd924e1772bd98bcdd6063486a633cf8c1b84353dcbf1dde23904a94",
      warning_type: "Cross-Site Scripting",
      line: 1,
      message: /^Unescaped\ model\ attribute/,
      confidence: 0,
      relative_path: "app/views/things/_thing.html.erb",
      code: s(:call, s(:call, s(:const, :Thing), :new), :name),
      user_input: nil
  end

  def test_cross_site_scripting_haml6_attribute_builder
    assert_no_warning check_name: "CrossSiteScripting",
      type: :template,
      warning_code: 2,
      fingerprint: "26ce9d920c75d29438b84cd3a45efdf4a7235d883d133937445c31c627bbc791",
      warning_type: "Cross-Site Scripting",
      line: 1,
      message: /^Unescaped\ model\ attribute/,
      confidence: 2,
      relative_path: "app/views/users/dom_id.haml",
      code: s(:call, s(:colon2, s(:colon3, :Haml), :AttributeBuilder), :build_id, s(:true), s(:call, nil, :dom_id, s(:call, s(:const, :User), :first))),
      user_input: s(:call, s(:const, :User), :first)
  end

  def test_sql_injection_permit_or_false_positive
    assert_no_warning check_name: "SQL",
      type: :warning,
      warning_code: 0,
      fingerprint: "ad3963321ca8cbee045dce7efd357265432d14700f6cfb791b22da0395ad4fb9",
      warning_type: "SQL Injection",
      line: 74,
      message: /^Possible\ SQL\ injection/,
      confidence: 0,
      relative_path: "app/controllers/users_controller.rb",
      code: s(:call, s(:const, :Thing), :find_by, s(:or, s(:call, s(:params), :permit, s(:lit, :foo_uid)), s(:hash, s(:lit, :id), s(:call, s(:params), :require, s(:lit, :model_id))))),
      user_input: s(:call, s(:params), :permit, s(:lit, :foo_uid))
  end

  def test_sql_injection_count_false_positive
    assert_no_warning check_name: "SQL",
      type: :warning,
      warning_code: 0,
      fingerprint: "cd09d75803f54d86ed5479758dcbb82c2ca9a29626fecd01a2bb5000b63b3aa6",
      warning_type: "SQL Injection",
      line: 78,
      message: /^Possible\ SQL\ injection/,
      confidence: 2,
      relative_path: "app/controllers/users_controller.rb",
      code: s(:call, s(:gvar, :$stats), :count, s(:dstr, "thing.", s(:evstr, s(:call, nil, :variable))), s(:hash, s(:lit, :tags), s(:hash, s(:lit, :cool), s(:str, "stuff")))),
      user_input: s(:call, nil, :variable)
  end

  def test_sql_injection_count_less_false_positive
    assert_warning check_name: "SQL",
      type: :warning,
      warning_code: 0,
      fingerprint: "3f3281fe16319fd58d1bbd66515c61aa0962c1b7ab5f79421ed1c113271c9204",
      warning_type: "SQL Injection",
      line: 79,
      message: /^Possible\ SQL\ injection/,
      confidence: 1,
      relative_path: "app/controllers/users_controller.rb",
      code: s(:call, s(:call, nil, :not_ar_model), :count, s(:dstr, "something - ", s(:evstr, s(:call, s(:params), :[], s(:lit, :x))))),
      user_input: s(:call, s(:params), :[], s(:lit, :x))
  end

  def test_sql_injection_compact_blank_false_positive
    assert_no_warning check_name: "SQL",
      type: :warning,
      warning_type: "SQL Injection",
      relative_path: "app/controllers/users_controller.rb",
      code: s(:call, s(:const, :User), :where, s(:call, s(:call, s(:call, s(:params), :permit, s(:lit, :foo), s(:lit, :bar)), :slice, s(:lit, :foo), s(:lit, :bar)), :compact_blank))
  end

  def test_sql_injection_compact_false_positive
    assert_no_warning check_name: "SQL",
      type: :warning,
      warning_type: "SQL Injection",
      relative_path: "app/controllers/users_controller.rb",
      code: s(:call, s(:const, :User), :where, s(:call, s(:call, s(:call, s(:params), :permit, s(:lit, :foo), s(:lit, :bar)), :slice, s(:lit, :foo), s(:lit, :bar)), :compact))
  end

  def test_sql_injection_still_warns_on_interpolation
    assert_warning check_name: "SQL",
      type: :warning,
      warning_code: 0,
      fingerprint: "8ddf1c9f218b2b7736160bc3d6cbd90c4a325b9dd27a7dd0d38c32b6e8e98fa6",
      warning_type: "SQL Injection",
      line: 95,
      message: /^Possible\ SQL\ injection/,
      confidence: 0,
      relative_path: "app/controllers/users_controller.rb",
      user_input: s(:call, s(:params), :[], s(:lit, :name))
  end

  def test_cross_site_scripting_haml_build_class
    assert_no_warning check_name: "CrossSiteScripting",
      type: :template,
      warning_code: 2,
      fingerprint: "214e56241bc5c1fd669009d38cb9ebb96fcd44c3f20673f5fa8f8cdc2dd58f4d",
      warning_type: "Cross-Site Scripting",
      line: 1,
      message: /^Unescaped\ model\ attribute/,
      confidence: 2,
      relative_path: "app/views/users/build_class.haml",
      code: s(:call, s(:colon2, s(:colon3, :Haml), :AttributeBuilder), :build_class, s(:true), s(:call, s(:str, "test-list__item"), :freeze), s(:call, s(:call, s(:const, :User), :first), :name)),
      user_input: s(:call, s(:call, s(:const, :User), :first), :name)
  end

  def test_sql_injection_enum_positional_syntax
    assert_no_warning check_name: "SQL",
      type: :warning,
      warning_code: 0,
      fingerprint: "5d2341aac7ee7ce2a26f807db710bbb179a532114f8ad49d043e34e9ae570d76",
      warning_type: "SQL Injection",
      line: 7,
      message: /^Possible\ SQL\ injection/,
      confidence: 0,
      relative_path: "app/models/enum_repro.rb",
      code: s(:call, nil, :where, s(:dstr, "thing IN (", s(:evstr, s(:call, s(:call, s(:const, :EnumRepro), :statuses), :[], s(:lit, :start))), s(:str, ")"))),
      user_input: s(:call, s(:call, s(:const, :EnumRepro), :statuses), :[], s(:lit, :start))
  end

  def test_sql_injection_enum_old_style_syntax_still_safe
    assert_no_warning check_name: "SQL",
      type: :warning,
      warning_type: "SQL Injection",
      relative_path: "app/models/enum_repro.rb",
      line: 16
  end

  def test_command_injection_1
    assert_no_warning check_name: "Execute",
      type: :warning,
      warning_code: 14,
      warning_type: "Command Injection",
      line: 3,
      message: /^Possible\ command\ injection/,
      confidence: 1,
      relative_path: "lib/cmd.rb",
      code: s(:call, s(:const, :Open3), :capture3, s(:str, "git"), s(:str, "diff"), s(:str, "origin/main"), s(:call, s(:dstr, "origin/", s(:evstr, s(:call, nil, :release_branch))), :shellescape)),
      user_input: s(:call, nil, :release_branch)
  end

  def test_remote_code_execution_ruby2shell
    assert_warning check_name: "Ruby2Shell",
      type: :warning,
      warning_code: 130,
      fingerprint: "3e15b710ae7f3639965d5906699731a1b8e896c0e4fc419fe8b71571a0f18113",
      warning_type: "Remote Code Execution",
      line: 3,
      message: /^Ruby\ 4\.0\.1\ has\ a\ critical\ remote\ code\ ex/,
      confidence: 0,
      relative_path: "Gemfile",
      code: nil,
      user_input: nil
  end

  def test_command_injection_llm_response
    assert_warning check_name: "Execute",
      type: :warning,
      warning_code: 14,
      fingerprint: "1979b7ada19958c6e6bcda52ae31d819037506d3a160d088fb2876860a3564be",
      warning_type: "Command Injection",
      line: 7,
      message: /^Possible\ command\ injection/,
      confidence: 0,
      relative_path: "app/controllers/chats_controller.rb",
      code: s(:call, nil, :system, s(:call, s(:call, s(:call, s(:const, :RubyLLM), :chat), :ask, s(:str, "Which cleanup command should run?")), :content)),
      user_input: s(:call, s(:call, s(:const, :RubyLLM), :chat), :ask, s(:str, "Which cleanup command should run?"))
  end

  def test_dangerous_eval_llm_response
    assert_warning check_name: "Evaluation",
      type: :warning,
      warning_code: 13,
      fingerprint: "dfc31c48dab0623d7c185eeb546f77773f80827cf8efa24728d9401d9e8bd91e",
      warning_type: "Dangerous Eval",
      line: 12,
      message: /^LLM\ response\ evaluated\ as\ code/,
      confidence: 0,
      relative_path: "app/controllers/chats_controller.rb",
      code: s(:call, nil, :eval, s(:call, s(:call, s(:call, s(:call, s(:const, :RubyLLM), :chat), :with_instructions, s(:str, "Reply with Ruby only")), :ask, s(:str, "Tidy the inbox")), :content)),
      user_input: s(:call, s(:call, s(:call, s(:const, :RubyLLM), :chat), :with_instructions, s(:str, "Reply with Ruby only")), :ask, s(:str, "Tidy the inbox"))
  end

  def test_dangerous_send_llm_response
    assert_warning check_name: "Send",
      type: :warning,
      warning_code: 23,
      fingerprint: "9f19ff5031f873419794823ab0345fc3a09adefccb687295d3d8973d24378063",
      warning_type: "Dangerous Send",
      line: 16,
      message: /^User\ controlled\ method\ execution/,
      confidence: 0,
      relative_path: "app/controllers/chats_controller.rb",
      code: s(:call, nil, :send, s(:call, s(:call, s(:call, s(:colon2, s(:const, :RubyLLM), :Chat), :new), :ask, s(:str, "Which method should run next?")), :content)),
      user_input: s(:call, s(:call, s(:colon2, s(:const, :RubyLLM), :Chat), :new), :ask, s(:str, "Which method should run next?"))
  end

  def test_sql_injection_openai_response
    assert_warning check_name: "SQL",
      type: :warning,
      warning_code: 0,
      fingerprint: "0c1d99887d5b529e7c7d41d8086c86b1f0d29fd6ba3ba5e77f7265a8928aaaf8",
      warning_type: "SQL Injection",
      line: 21,
      message: /^Possible\ SQL\ injection/,
      confidence: 0,
      relative_path: "app/controllers/chats_controller.rb",
      code: s(:call, s(:const, :User), :where, s(:call, s(:call, s(:call, s(:call, s(:call, s(:call, s(:call, s(:call, s(:colon2, s(:const, :OpenAI), :Client), :new), :chat), :completions), :create, s(:hash, s(:lit, :model), s(:str, "gpt-5"), s(:lit, :messages), s(:array))), :choices), :first), :message), :content)),
      user_input: s(:call, s(:call, s(:call, s(:call, s(:colon2, s(:const, :OpenAI), :Client), :new), :chat), :completions), :create, s(:hash, s(:lit, :model), s(:str, "gpt-5"), s(:lit, :messages), s(:array)))
  end

  def test_unsafe_reflection_anthropic_response
    assert_warning check_name: "UnsafeReflection",
      type: :warning,
      warning_code: 24,
      fingerprint: "d68a1c3515bf167ec1e0c049fb756fcec1755373e6a0c13ccf1b18c7d66be6f2",
      warning_type: "Remote Code Execution",
      line: 25,
      message: /^Unsafe\ reflection\ method\ `constantize`\ c/,
      confidence: 0,
      relative_path: "app/controllers/chats_controller.rb",
      code: s(:call, s(:call, s(:call, s(:call, s(:call, s(:call, s(:call, s(:colon2, s(:const, :Anthropic), :Client), :new), :messages), :create, s(:hash, s(:lit, :model), s(:str, "claude-sonnet-5-5"), s(:lit, :max_tokens), s(:lit, 10), s(:lit, :messages), s(:array))), :content), :first), :text), :constantize),
      user_input: s(:call, s(:call, s(:call, s(:colon2, s(:const, :Anthropic), :Client), :new), :messages), :create, s(:hash, s(:lit, :model), s(:str, "claude-sonnet-5-5"), s(:lit, :max_tokens), s(:lit, 10), s(:lit, :messages), s(:array)))
  end

  def test_cross_site_scripting_llm_response
    assert_warning check_name: "CrossSiteScripting",
      type: :template,
      warning_code: 2,
      fingerprint: "646d62d8034210e5f8b0d5456fb50a43624a043472148a2fdc08cab8d309405d",
      warning_type: "Cross-Site Scripting",
      line: 1,
      message: /^Unescaped\ LLM\ response/,
      confidence: 0,
      relative_path: "app/views/chats/show.html.erb",
      code: s(:call, s(:call, s(:const, :RubyLLM), :chat), :ask, s(:str, "Summarize the latest support ticket")),
      user_input: nil
  end

  def test_command_injection_unknown_ask_is_not_llm_response
    assert_no_warning check_name: "Execute",
      type: :warning,
      warning_code: 14,
      warning_type: "Command Injection",
      line: 30,
      relative_path: "app/controllers/chats_controller.rb"
  end
end
