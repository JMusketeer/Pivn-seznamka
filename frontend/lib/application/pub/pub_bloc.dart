import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/pub_repository.dart';
import '../../core/errors/exceptions.dart';
import '../../data/models/pub_models.dart';
import 'pub_event.dart';
import 'pub_state.dart';

class PubBloc extends Bloc<PubEvent, PubState> {
  final PubRepository pubRepository;

  PubBloc({required this.pubRepository}) : super(PubInitial()) {
    on<LoadPubsRequested>(_onLoadPubsRequested);
    on<LoadMyVoteRequested>(_onLoadMyVoteRequested);
    on<AddPubRequested>(_onAddPubRequested);
    on<VotePubRequested>(_onVotePubRequested);
    on<ChangeVoteRequested>(_onChangeVoteRequested);
  }

  Future<void> _onLoadPubsRequested(
    LoadPubsRequested event,
    Emitter<PubState> emit,
  ) async {
    emit(PubLoading());

    try {
      final pubsResponse = await pubRepository.getPubs();
      final myVote = await pubRepository.getMyVote();

      emit(PubsLoaded(
        pubs: pubsResponse.pubs,
        myVote: myVote,
      ));
    } on ServerException catch (e) {
      emit(PubError(message: e.message));
    } on NetworkException catch (e) {
      emit(PubError(message: e.message));
    } catch (e) {
      emit(PubError(message: 'Neočekávaná chyba: $e'));
    }
  }

  Future<void> _onLoadMyVoteRequested(
    LoadMyVoteRequested event,
    Emitter<PubState> emit,
  ) async {
    try {
      final myVote = await pubRepository.getMyVote();

      if (state is PubsLoaded) {
        final currentState = state as PubsLoaded;
        emit(PubsLoaded(
          pubs: currentState.pubs,
          myVote: myVote,
        ));
      }
    } catch (e) {
      // Silently fail - not critical
    }
  }

  Future<void> _onAddPubRequested(
    AddPubRequested event,
    Emitter<PubState> emit,
  ) async {
    try {
      final response = await pubRepository.addPub(
        AddPubRequest(name: event.name),
      );

      emit(PubAdded(pub: response.pub));

      // Reload pubs list
      add(LoadPubsRequested());
    } on ServerException catch (e) {
      emit(PubError(message: e.message));
    } on NetworkException catch (e) {
      emit(PubError(message: e.message));
    } catch (e) {
      emit(PubError(message: 'Neočekávaná chyba: $e'));
    }
  }

  Future<void> _onVotePubRequested(
    VotePubRequested event,
    Emitter<PubState> emit,
  ) async {
    try {
      final response = await pubRepository.votePub(
        VotePubRequest(idPub: event.idPub),
      );

      emit(PubVoted(pub: response.pub));

      // Reload pubs list
      add(LoadPubsRequested());
    } on ServerException catch (e) {
      emit(PubError(message: e.message));
    } on NetworkException catch (e) {
      emit(PubError(message: e.message));
    } catch (e) {
      emit(PubError(message: 'Neočekávaná chyba: $e'));
    }
  }

  Future<void> _onChangeVoteRequested(
    ChangeVoteRequested event,
    Emitter<PubState> emit,
  ) async {
    try {
      final response = await pubRepository.changeVote(
        VotePubRequest(idPub: event.idPub),
      );

      emit(PubVoted(pub: response.pub));

      // Reload pubs list
      add(LoadPubsRequested());
    } on ServerException catch (e) {
      emit(PubError(message: e.message));
    } on NetworkException catch (e) {
      emit(PubError(message: e.message));
    } catch (e) {
      emit(PubError(message: 'Neočekávaná chyba: $e'));
    }
  }
}
